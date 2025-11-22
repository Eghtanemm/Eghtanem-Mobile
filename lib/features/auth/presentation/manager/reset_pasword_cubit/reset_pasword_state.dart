part of 'reset_pasword_cubit.dart';

abstract class ResetPaswordState {

}

final class ResetPaswordInitial extends ResetPaswordState {}

final class ResetPaswordLoading extends ResetPaswordState {}

final class ResetPaswordSuccess extends ResetPaswordState {}

final class ResetPaswordError extends ResetPaswordState {
  final String message;
  ResetPaswordError(this.message);
}
