import 'dart:convert';
import '../../../../core/network/api_client.dart';

class AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSource({required this.apiClient});

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await apiClient.postPublic('/auth/login', body: {'email': email, 'password': password});
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String profileType,
    String? civility,
    String? telephone,
    String? nationality,
  }) async {
    final response = await apiClient.postPublic('/auth/register', body: {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'password': password,
      'profileType': profileType,
      if (civility != null) 'civility': civility,
      if (telephone != null) 'telephone': telephone,
      if (nationality != null) 'nationality': nationality,
    });
    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Registration failed');
    }
  }

  Future<String> refreshToken(String token) async {
    final response = await apiClient.postPublic('/auth/refresh', body: {'refreshToken': token});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['accessToken'] as String;
    } else {
      throw Exception('Token refresh failed');
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await apiClient.postPublic('/auth/forgot-password', body: {'email': email});
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to send reset email');
    }
  }

  Future<Map<String, dynamic>> resetPassword(String token, String password) async {
    final response = await apiClient.postPublic('/auth/reset-password', body: {'token': token, 'password': password});
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to reset password');
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String token) async {
    final response = await apiClient.postPublic('/auth/verify-email', body: {'token': token});
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Email verification failed');
    }
  }

  Future<Map<String, dynamic>> resendVerificationEmail(String email) async {
    final response = await apiClient.postPublic('/auth/resend-verification', body: {'email': email});
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to resend verification email');
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String nom,
    required String prenom,
    required String profileType,
    String? civility,
    String? telephone,
    String? currentPassword,
    String? newPassword,
  }) async {
    final response = await apiClient.patch('/auth/profile', body: {
      'nom': nom,
      'prenom': prenom,
      'profileType': profileType,
      if (civility != null) 'civility': civility,
      if (telephone != null) 'telephone': telephone,
      if (currentPassword != null) 'currentPassword': currentPassword,
      if (newPassword != null) 'newPassword': newPassword,
    });
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Profile update failed');
    }
  }
}
