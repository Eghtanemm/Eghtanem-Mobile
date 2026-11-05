import 'package:equatable/equatable.dart';

abstract class SocialLoginState extends Equatable {
  const SocialLoginState();

  @override
  List<Object?> get props => [];
}

class SocialLoginInitial extends SocialLoginState {}

class SocialLoginLoading extends SocialLoginState {}

class SocialLoginSuccess extends SocialLoginState {}

class SocialLoginError extends SocialLoginState {
  const SocialLoginError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
