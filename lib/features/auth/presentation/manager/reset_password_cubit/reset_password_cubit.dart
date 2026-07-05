import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this._authRepository) : super(ResetPasswordInitial());

  final AuthRepository _authRepository;
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  String? email;
  String? resetToken;

  Future<void> resetPassword() async {
    if (!formKey.currentState!.validate()) return;
    if (email == null || resetToken == null) return;
    emit(ResetPasswordLoading());
    try {
      await _authRepository.resetPassword(
        email: email!,
        password: passwordController.text,
        resetToken: resetToken!,
      );
      emit(ResetPasswordSuccess());
    } on Exception catch (e) {
      emit(ResetPasswordError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }
}
