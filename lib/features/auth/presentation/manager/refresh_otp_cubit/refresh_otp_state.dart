part of 'refresh_otp_cubit.dart';

abstract class RefreshOtpState extends Equatable {
  const RefreshOtpState();

  @override
  List<Object?> get props => [];
}

final class RefreshOtpInitial extends RefreshOtpState {}

final class RefreshOtpLoading extends RefreshOtpState {}

final class RefreshOtpSuccess extends RefreshOtpState {}

final class RefreshOtpError extends RefreshOtpState {
  final String message;
  const RefreshOtpError(this.message);

  @override
  List<Object?> get props => [message];
}
