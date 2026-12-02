import 'package:bookia/core/services/local/shared_pref.dart';
import 'package:bookia/features/auth/data/data_source/remote_data_source.dart';
import 'package:bookia/features/auth/data/repo/auth_repo_impl.dart';
import 'package:bookia/features/auth/domain/repo/auth_repo.dart';
import 'package:bookia/features/auth/domain/usecase/login_usecase.dart';
import 'package:bookia/features/auth/domain/usecase/register_usecase.dart';
import 'package:bookia/features/auth/presentation/login_register/cubit/auth_cubit.dart';
import 'package:get_it/get_it.dart';

var getIt = GetIt.instance;

void setupServiceLocator() {
  // Data sources

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );
  // Repositories

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(authRemoteDataSource: getIt<AuthRemoteDataSource>()),
  );

  // Use Cases

  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(authRepo: getIt<AuthRepo>()),
  );

  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(authRepo: getIt<AuthRepo>()),
  );

  // Cubits

  getIt.registerFactory(
    () => AuthCubit(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
    ),
  );

  // common services

  getIt.registerLazySingleton(() => SharedPref());
}
