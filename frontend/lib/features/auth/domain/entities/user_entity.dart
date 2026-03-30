import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String role;
  final bool isAdmin;
  final String? civility;
  final String? telephone;

  const UserEntity({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    required this.isAdmin,
    this.civility,
    this.telephone,
  });

  String get fullName => '$prenom $nom';

  bool get isProfileComplete => nom != '_pending_' && prenom != '_pending_';

  @override
  List<Object?> get props => [id, nom, prenom, email, role, isAdmin, civility, telephone];
}
