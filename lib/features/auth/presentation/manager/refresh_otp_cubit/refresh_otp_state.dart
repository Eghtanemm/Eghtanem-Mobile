part of 'refresh_otp_cubit.dart';

abstract class RefreshOtpState {}

final class RefreshOtpInitial extends RefreshOtpState {}

final class RefreshOtpLoading extends RefreshOtpState {}

final class RefreshOtpSuccess extends RefreshOtpState {}

final class RefreshOtpError extends RefreshOtpState {
  final String message;
  RefreshOtpError(this.message);
}
