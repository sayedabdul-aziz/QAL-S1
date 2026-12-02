import 'package:bookia/core/services/dio/apis.dart';
import 'package:bookia/core/services/dio/dio_provider.dart';
import 'package:bookia/core/services/dio/failure.dart';
import 'package:bookia/core/services/local/shared_pref.dart';
import 'package:bookia/features/auth/data/models/auth_params.dart';
import 'package:bookia/features/auth/data/models/auth_response/auth_response.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRemoteDataSource {
  Future<Either<Failure, AuthResponse>> login(AuthParams authParams);
  Future<Either<Failure, AuthResponse>> register(AuthParams authParams);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  @override
  Future<Either<Failure, AuthResponse>> login(AuthParams authParams) async {
    var response = await DioProvider.post(
      endpoint: Apis.login,
      data: authParams.toJson(),
    );

    return response.fold(
      (l) {
        return Left(l);
      },
      (r) {
        return _mapAuthResponse(r);
      },
    );
  }

  @override
  Future<Either<Failure, AuthResponse>> register(AuthParams authParams) async {
    var response = await DioProvider.post(
      endpoint: Apis.register,
      data: authParams.toJson(),
    );

    return response.fold(
      (l) {
        return Left(l);
      },
      (r) {
        return _mapAuthResponse(r);
      },
    );
  }

  Either<Failure, AuthResponse> _mapAuthResponse(
    Map<String, dynamic> response,
  ) {
    try {
      var data = AuthResponse.fromJson(response);
      SharedPref.setUserData(data.user);
      SharedPref.setToken(data.token);
      return Right(data);
    } on Exception catch (e) {
      return Left(ParsingFailure(message: e.toString()));
    }
  }
}
