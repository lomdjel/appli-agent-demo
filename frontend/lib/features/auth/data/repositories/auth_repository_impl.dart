import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';
import 'dart:convert';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({required this.remoteDataSource, required this.secureStorage});

  @override
  Future<({String accessToken, String refreshToken, UserEntity user})> login(String email, String password) async {
    final data = await remoteDataSource.login(email, password);
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken'] as String;

    await secureStorage.write(key: 'access_token', value: accessToken);
    await secureStorage.write(key: 'refresh_token', value: refreshToken);
    await secureStorage.write(key: 'user', value: jsonEncode(data['user']));

    return (accessToken: accessToken, refreshToken: refreshToken, user: user);
  }

  @override
  Future<({String accessToken, String refreshToken, UserEntity user})> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String profileType,
    String? civility,
    String? telephone,
    String? nationality,
  }) async {
    await remoteDataSource.register(
      nom: nom,
      prenom: prenom,
      email: email,
      password: password,
      profileType: profileType,
      civility: civility,
      telephone: telephone,
      nationality: nationality,
    );
    // Registration now requires email verification before login
    // Return a dummy record - the bloc will handle the new flow
    throw Exception('VERIFICATION_REQUIRED');
  }

  @override
  Future<String> refreshToken(String token) async {
    final newToken = await remoteDataSource.refreshToken(token);
    await secureStorage.write(key: 'access_token', value: newToken);
    return newToken;
  }

  @override
  Future<void> logout() async {
    await secureStorage.deleteAll();
  }

  @override
  Future<String?> getStoredToken() async {
    return secureStorage.read(key: 'access_token');
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final userJson = await secureStorage.read(key: 'user');
    if (userJson == null) return null;
    return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  @override
  Future<void> forgotPassword(String email) async {
    await remoteDataSource.forgotPassword(email);
  }

  @override
  Future<void> resetPassword(String token, String password) async {
    await remoteDataSource.resetPassword(token, password);
  }

  @override
  Future<void> verifyEmail(String token) async {
    await remoteDataSource.verifyEmail(token);
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    await remoteDataSource.resendVerificationEmail(email);
  }

  @override
  Future<UserEntity> updateProfile({
    required String nom,
    required String prenom,
    required String profileType,
    String? civility,
    String? telephone,
    String? currentPassword,
    String? newPassword,
  }) async {
    final data = await remoteDataSource.updateProfile(
      nom: nom,
      prenom: prenom,
      profileType: profileType,
      civility: civility,
      telephone: telephone,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await secureStorage.write(key: 'user', value: jsonEncode(data['user']));

    return user;
  }
}
