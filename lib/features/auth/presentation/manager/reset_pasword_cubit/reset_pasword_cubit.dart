import 'package:bloc/bloc.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter/material.dart';

part 'reset_pasword_state.dart';

class ResetPaswordCubit extends Cubit<ResetPaswordState> {
  ResetPaswordCubit() : super(ResetPaswordInitial());
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
late   String? email;
late   String? resetToken;
 Future< void> resetPassword()async {
  if (!formKey.currentState!.validate()) return;
  if(email==null||resetToken==null) return;
    emit(ResetPaswordLoading());
try {
  await AuthRepositoryImpl().resetPassword(
    email: email!,
    password: passwordController.text,
    resetToken: resetToken!
  );
    emit(ResetPaswordSuccess());
} on Exception catch (e) {
  emit(ResetPaswordError(e.toString()));
}
  }
}
