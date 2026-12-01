import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:egtanem_application/core/utilities/analytics_service.dart';
import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

part 'verify_otp_state.dart';

class VerifyOtpCubit extends Cubit<VerifyOtpState> {
  VerifyOtpCubit(this._authRepository, this._analytics)
      : super(VerifyOtpInitial());

  final AuthRepository _authRepository;
  final AnalyticsService _analytics;

  String? otpCode;
  Future<void> verifyOtp({
    required String email,
  }) async {
    log('otpCode: $otpCode email: $email');
    if (otpCode == null || otpCode!.length < 6) {
      emit(VerifyOtpError("يرجى إدخال رمز التحقق"));
      return;
    }
    emit(VerifyOtpLoading());
    try {
      await _authRepository.verifyOtp(email: email, otpCode: otpCode!);
      await _analytics.logSignUp('email');
      emit(VerifyOtpSuccess());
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
