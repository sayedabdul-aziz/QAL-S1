# Auth feature architecture

Bookia splits login and registration across the Flutter UI, `AuthCubit`, a repository, and a remote data source. The screens handle form validation and react to state changes. The data source handles API requests, response mapping, and session storage.

## Layers and dependencies

| Layer | Responsibilities |
| --- | --- |
| Presentation | [LoginScreen](../lib/features/auth/presentation/login_register/page/login_screen.dart) and [RegisterScreen](../lib/features/auth/presentation/login_register/page/register_screen.dart) validate the form. [AuthCubit](../lib/features/auth/presentation/login_register/cubit/auth_cubit.dart) reads the input, calls the repository, and emits [auth states](../lib/features/auth/presentation/login_register/cubit/auth_states.dart). |
| Repository | [AuthRepo](../lib/features/auth/data/repo/auth_repo.dart) declares `login` and `register`. [AuthRepoImpl](../lib/features/auth/data/repo/auth_repo_impl.dart) implements both and forwards each call to its `AuthRemoteDataSource`. |
| Remote data source | [AuthRemoteDataSourceImpl](../lib/features/auth/data/data_source/remote_data_source.dart) implements the `AuthRemoteDataSource` contract. It serializes `AuthParams`, calls the auth endpoints, maps successful payloads to `AuthResponse`, and saves the user and token. |
| Shared services | [DioProvider](../lib/core/services/dio/dio_provider.dart) sends HTTP requests and maps responses and exceptions to `Either`. [SharedPref](../lib/core/services/local/shared_pref.dart) delegates session writes to `SharedPreferences`. |

The [router](../lib/core/routes/routes.dart) creates a separate `AuthCubit` for each auth route through `BlocProvider`. The Cubit creates `AuthRepoImpl` with `AuthRemoteDataSourceImpl` as its constructor argument. The Cubit field is typed as `AuthRepoImpl`, and the repository's data source field is typed as `AuthRemoteDataSource`. The `AuthRepo` contract lives under `data/repo`, and the Cubit calls the repository directly.

## Login call flow

```text
LoginScreen.onPressed
└─ formKey.currentState!.validate()
   └─ AuthCubit.login()                                        [valid form]
      ├─ emit(AuthLoadingState()) → showLoadingDialog(context)
      ├─ AuthParams(email: emailController.text, password: passwordController.text)
      ├─ AuthRepoImpl.login(authParams)
      │  └─ AuthRemoteDataSourceImpl.login(authParams)
      │     ├─ authParams.toJson()
      │     ├─ DioProvider.post(endpoint: Apis.login, data: json)
      │     │  ├─ dio.post('/login', ..., options: Options(...))
      │     │  ├─ _handleResponse(response)                    [response received]
      │     │  │  └─ BaseResponse.fromJson(json)               [200/201 with data field]
      │     │  └─ _handleDioError(e)                           [DioException]
      │     └─ response.fold(...)
      │        ├─ Left(failure) → return Left(failure)
      │        └─ Right(body) → _mapAuthResponse(body)
      │           ├─ AuthResponse.fromJson(body)
      │           │  └─ User.fromJson(userJson) → User(...)    [user present]
      │           ├─ SharedPref.setUserData(data.user)         [writes when user is present]
      │           │  ├─ user.toJson()
      │           │  ├─ jsonEncode(userMap)
      │           │  └─ setString(kUserData, json) → prefs.setString(...)
      │           ├─ SharedPref.setToken(data.token)           [writes when token is present]
      │           │  └─ setString(kToken, token) → prefs.setString(...)
      │           └─ return Right(data) or Left(ParsingFailure(...)) on a caught Exception
      └─ response.fold(...)                                   [result forwarded by repository]
         ├─ Left(failure) → emit(AuthErrorState(failure.message))
         │  └─ LoginScreen listener → pop(context) → showMyToast(context, state.error)
         └─ Right(data) → emit(AuthSuccessState())
            └─ LoginScreen listener → pushToBase(context, RouteNames.main)
```

`DioProvider` treats HTTP `200` and `201` as successful and unwraps the `data` field when present. It returns `Left(ServerFailure(...))` for unsuccessful HTTP responses and Dio errors, using the API message for a bad response when available. Caught parsing exceptions during response mapping become `Left(ParsingFailure(...))`, and other exceptions caught by `post()` become `Left(UnknownFailure(...))`.

The remote data source returns `Future<Either<Failure, AuthResponse>>`, and the repository forwards that result. The source calls both session setters before returning `Right(data)`. The setters return `void` and start the preference writes without awaiting them.

## Registration

`RegisterScreen` validates its form and calls `AuthCubit.register()`. The Cubit adds `name` and `passwordConfirmation` to `AuthParams`, then calls `AuthRepoImpl.register(authParams)`. The repository forwards the call to `AuthRemoteDataSourceImpl.register(authParams)`, which serializes the request, posts to `Apis.register` (`/register`), and uses the same `_mapAuthResponse()` helper. The registration screen reacts to loading, error, and success states in the same way as the login screen.
