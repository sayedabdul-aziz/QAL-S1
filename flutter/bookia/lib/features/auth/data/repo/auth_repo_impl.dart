import 'package:bookia/core/services/dio/failure.dart';
import 'package:bookia/features/auth/data/data_source/remote_data_source.dart';
import 'package:bookia/features/auth/data/models/auth_params.dart';
import 'package:bookia/features/auth/data/models/auth_response/auth_response.dart';
import 'package:bookia/features/auth/domain/repo/auth_repo.dart';
import 'package:dartz/dartz.dart';

class AuthRepoImpl implements AuthRepo {
  final AuthRemoteDataSource authRemoteDataSource;

  AuthRepoImpl({required this.authRemoteDataSource});
  @override
  Future<Either<Failure, AuthResponse>> login(AuthParams authParams) {
    return authRemoteDataSource.login(authParams);
  }

  @override
  Future<Either<Failure, AuthResponse>> register(AuthParams authParams) {
    return authRemoteDataSource.register(authParams);
  }
}
