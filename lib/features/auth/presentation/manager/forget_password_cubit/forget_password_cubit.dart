import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository_impl.dart';
part 'forget_password_state.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  ForgetPasswordCubit() : super(ForgetPasswordInitial());

  Future<void> forgetPassword(final String email) async {
    emit(ForgetPasswordLoading());
    try {
      await AuthRepositoryImpl().forgotPassword(email: email);
      emit(ForgetPasswordSuccess());
    } catch (error) {
      log(error.toString());
      emit(ForgetPasswordError());
    }
  }
}
