part of 'verify_forget_otp_cubit.dart';

abstract class VerifyForgetOtpState {

}

final class VerifyOtpInitial extends VerifyForgetOtpState {}
final class VerifyOtpLoading extends VerifyForgetOtpState {}
final class VerifyOtpSuccess extends VerifyForgetOtpState {
  final String resetToken;
  VerifyOtpSuccess(this.resetToken);
}
final class VerifyOtpError extends VerifyForgetOtpState {
  final String message;
  VerifyOtpError(this.message);
}
