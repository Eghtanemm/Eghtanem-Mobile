import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/auth/data/services/forgot_otp_response.dart';
import 'package:equatable/equatable.dart';

part 'verify_forget_otp_state.dart';

class VerifyForgetOtpCubit extends Cubit<VerifyForgetOtpState> {
  VerifyForgetOtpCubit(this._authRepository) : super(VerifyOtpInitial());

  final AuthRepository _authRepository;

  String? otpCode;

  Future<void> verifyOtp({
    required String email,
  }) async {
    if (otpCode == null || otpCode!.length < 6) {
      emit(VerifyOtpError("يرجى إدخال رمز التحقق"));
      return;
    }
    emit(VerifyOtpLoading());
    try {
      ForgotOtpResponse response =
          await _authRepository.verifyResetCode(email: email, code: otpCode!);
      emit(VerifyOtpSuccess(response.resetToken));
    } catch (error) {
      String errorMessage = "رمز التحقق غير صحيح";

      if (error is DioException && error.response != null) {
        final responseData = error.response?.data;

        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('message')) {
          final messageData = responseData['message'];

          if (messageData is List) {
            errorMessage = messageData.join("\n"); // Convert list to string
          } else if (messageData is String) {
            errorMessage = messageData;
          }
        }
      }
      emit(VerifyOtpError(errorMessage));
    }
  }
}
