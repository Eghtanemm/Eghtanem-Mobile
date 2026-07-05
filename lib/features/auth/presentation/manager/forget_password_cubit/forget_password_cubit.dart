import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
part 'forget_password_state.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  ForgetPasswordCubit(this._authRepository) : super(ForgetPasswordInitial());

  final AuthRepository _authRepository;

  Future<void> forgetPassword(final String email) async {
    emit(ForgetPasswordLoading());
    try {
      await _authRepository.forgotPassword(email: email);
      emit(ForgetPasswordSuccess());
    } catch (error) {
      log(error.toString());
      emit(ForgetPasswordError(error.toString()));
    }
  }
}
