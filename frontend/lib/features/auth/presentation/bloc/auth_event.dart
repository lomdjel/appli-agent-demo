import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String nom;
  final String prenom;
  final String email;
  final String password;
  final String profileType;
  final String? civility;
  final String? telephone;
  final String? nationality;

  const AuthRegisterRequested({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.password,
    required this.profileType,
    this.civility,
    this.telephone,
    this.nationality,
  });

  @override
  List<Object?> get props => [nom, prenom, email, password, profileType, civility, telephone, nationality];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthForgotPasswordRequested extends AuthEvent {
  final String email;

  const AuthForgotPasswordRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthResetPasswordRequested extends AuthEvent {
  final String token;
  final String password;

  const AuthResetPasswordRequested({required this.token, required this.password});

  @override
  List<Object?> get props => [token, password];
}

class AuthResendVerificationRequested extends AuthEvent {
  final String email;

  const AuthResendVerificationRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthUpdateProfileRequested extends AuthEvent {
  final String nom;
  final String prenom;
  final String profileType;
  final String? civility;
  final String? telephone;
  final String? currentPassword;
  final String? newPassword;

  const AuthUpdateProfileRequested({
    required this.nom,
    required this.prenom,
    required this.profileType,
    this.civility,
    this.telephone,
    this.currentPassword,
    this.newPassword,
  });

  @override
  List<Object?> get props => [nom, prenom, profileType, civility, telephone, currentPassword, newPassword];
}
