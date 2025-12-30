import 'package:flutter/foundation.dart';

import '../datasources/remote/api_client.dart';
import '../datasources/local/secure_storage.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../../core/constants/api_constants.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storage = SecureStorageService();

  /// Login user
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final authResponse = AuthResponseModel.fromJson(response.data);

      // Save tokens if available
      if (authResponse.accessToken != null) {
        await _storage.saveAccessToken(authResponse.accessToken!);
      }
      if (authResponse.refreshToken != null) {
        await _storage.saveRefreshToken(authResponse.refreshToken!);
      }

      return authResponse;
    } catch (e) {
      debugPrint('❌ Login error: $e');
      rethrow;
    }
  }

  /// Register new user
  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      final authResponse = AuthResponseModel.fromJson(response.data);

      // Save tokens if available
      if (authResponse.accessToken != null) {
        await _storage.saveAccessToken(authResponse.accessToken!);
      }
      if (authResponse.refreshToken != null) {
        await _storage.saveRefreshToken(authResponse.refreshToken!);
      }

      return authResponse;
    } catch (e) {
      debugPrint('❌ Registration error: $e');
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } catch (e) {
      debugPrint('❌ Logout error: $e');
    } finally {
      // Clear local storage
      await _storage.deleteAll();
    }
  }

  /// Get current user
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _apiClient.get(ApiConstants.me);
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Get current user error: $e');
      rethrow;
    }
  }

  /// Update user profile
  Future<UserModel> updateProfile({
    String? name,
    String? bio,
    String? cricketRole,
    String? battingStyle,
    String? bowlingStyle,
  }) async {
    try {
      final response = await _apiClient.put(
        ApiConstants.updateProfile,
        data: {
          if (name != null) 'name': name,
          if (bio != null) 'bio': bio,
          if (cricketRole != null) 'cricketRole': cricketRole,
          if (battingStyle != null) 'battingStyle': battingStyle,
          if (bowlingStyle != null) 'bowlingStyle': bowlingStyle,
        },
      );

      final user = UserModel.fromJson(response.data);

      return user;
    } catch (e) {
      debugPrint('❌ Update profile error: $e');
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        ApiConstants.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      debugPrint('❌ Change password error: $e');
      rethrow;
    }
  }

  /// Forgot password
  Future<void> forgotPassword({required String email}) async {
    try {
      await _apiClient.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );
    } catch (e) {
      debugPrint('❌ Forgot password error: $e');
      rethrow;
    }
  }

  /// Reset password
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        ApiConstants.resetPassword,
        data: {
          'token': token,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      debugPrint('❌ Reset password error: $e');
      rethrow;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storage.getAccessToken();
    return token != null;
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await _storage.getAccessToken();
  }
}
