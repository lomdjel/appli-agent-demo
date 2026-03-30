import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({String accessToken, String refreshToken, UserEntity user})> login(String email, String password);
  Future<({String accessToken, String refreshToken, UserEntity user})> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String profileType,
    String? civility,
    String? telephone,
    String? nationality,
  });
  Future<UserEntity> updateProfile({
    required String nom,
    required String prenom,
    required String profileType,
    String? civility,
    String? telephone,
    String? currentPassword,
    String? newPassword,
  });
  Future<String> refreshToken(String refreshToken);
  Future<void> logout();
  Future<String?> getStoredToken();
  Future<UserEntity?> getCurrentUser();
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String token, String password);
  Future<void> verifyEmail(String token);
  Future<void> resendVerificationEmail(String email);
}
