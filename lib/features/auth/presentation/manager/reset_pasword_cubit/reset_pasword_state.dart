part of 'reset_pasword_cubit.dart';

abstract class ResetPaswordState extends Equatable {
  const ResetPaswordState();

  @override
  List<Object?> get props => [];
}

final class ResetPaswordInitial extends ResetPaswordState {}

final class ResetPaswordLoading extends ResetPaswordState {}

final class ResetPaswordSuccess extends ResetPaswordState {}

final class ResetPaswordError extends ResetPaswordState {
  final String message;
  const ResetPaswordError(this.message);

  @override
  List<Object?> get props => [message];
}
