part of 'verify_forget_otp_cubit.dart';

abstract class VerifyForgetOtpState extends Equatable {
  const VerifyForgetOtpState();

  @override
  List<Object?> get props => [];
}

final class VerifyOtpInitial extends VerifyForgetOtpState {}

final class VerifyOtpLoading extends VerifyForgetOtpState {}

final class VerifyOtpSuccess extends VerifyForgetOtpState {
  final String resetToken;
  const VerifyOtpSuccess(this.resetToken);

  @override
  List<Object?> get props => [resetToken];
}

final class VerifyOtpError extends VerifyForgetOtpState {
  final String message;
  const VerifyOtpError(this.message);

  @override
  List<Object?> get props => [message];
}
