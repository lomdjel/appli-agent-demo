import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  final String accessToken;

  const AuthAuthenticated({required this.user, required this.accessToken});

  @override
  List<Object?> get props => [user, accessToken];
}

class AuthUnauthenticated extends AuthState {}

class AuthRegistrationSuccess extends AuthState {}

class AuthPasswordResetSent extends AuthState {}

class AuthPasswordResetSuccess extends AuthState {}

class AuthVerificationEmailSent extends AuthState {}

class AuthProfileUpdated extends AuthAuthenticated {
  const AuthProfileUpdated({required super.user, required super.accessToken});
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
