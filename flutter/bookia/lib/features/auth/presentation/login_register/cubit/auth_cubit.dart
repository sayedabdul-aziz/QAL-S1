import 'package:bookia/features/auth/data/models/auth_params.dart';
import 'package:bookia/features/auth/domain/usecase/login_usecase.dart';
import 'package:bookia/features/auth/domain/usecase/register_usecase.dart';
import 'package:bookia/features/auth/presentation/login_register/cubit/auth_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit({required this.loginUseCase, required this.registerUseCase})
    : super(AuthInitialState());
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();

  Future<void> login() async {
    emit(AuthLoadingState());
    var response = await loginUseCase.call(
      AuthParams(
        email: emailController.text,
        password: passwordController.text,
      ),
    );
    response.fold(
      (l) {
        emit(AuthErrorState(l.message));
      },
      (r) {
        emit(AuthSuccessState());
      },
    );
  }

  Future<void> register() async {
    emit(AuthLoadingState());
    var response = await registerUseCase.call(
      AuthParams(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        passwordConfirmation: passwordConfirmController.text,
      ),
    );
    response.fold(
      (l) {
        emit(AuthErrorState(l.message));
      },
      (r) {
        emit(AuthSuccessState());
      },
    );
  }
}
