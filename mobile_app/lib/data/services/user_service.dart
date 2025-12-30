import 'package:flutter/foundation.dart';
import '../datasources/remote/api_client.dart';
import '../models/user_model.dart';
import '../../core/constants/api_constants.dart';

class UserService {
  final ApiClient _apiClient = ApiClient();

  /// Get user profile
  Future<UserModel> getUserProfile() async {
    try {
      final response = await _apiClient.get(ApiConstants.userProfile);
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Get user profile error: $e');
      rethrow;
    }
  }

  /// Get user stats
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await _apiClient.get(ApiConstants.userStats);
      return response.data;
    } catch (e) {
      debugPrint('❌ Get user stats error: $e');
      rethrow;
    }
  }

  /// Update cricket profile
  Future<UserModel> updateCricketProfile({
    String? cricketRole,
    String? battingStyle,
    String? bowlingStyle,
    String? favoriteShot,
    int? yearsPlaying,
    String? cricketLevel,
  }) async {
    try {
      final response = await _apiClient.put(
        ApiConstants.updateCricketProfile,
        data: {
          if (cricketRole != null) 'cricketRole': cricketRole,
          if (battingStyle != null) 'battingStyle': battingStyle,
          if (bowlingStyle != null) 'bowlingStyle': bowlingStyle,
          if (favoriteShot != null) 'favoriteShot': favoriteShot,
          if (yearsPlaying != null) 'yearsPlaying': yearsPlaying,
          if (cricketLevel != null) 'cricketLevel': cricketLevel,
        },
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Update cricket profile error: $e');
      rethrow;
    }
  }

  /// Update preferences
  Future<UserModel> updatePreferences({
    bool? emailNotifications,
    bool? pushNotifications,
    String? theme,
    String? language,
  }) async {
    try {
      final response = await _apiClient.put(
        ApiConstants.updatePreferences,
        data: {
          if (emailNotifications != null)
            'emailNotifications': emailNotifications,
          if (pushNotifications != null) 'pushNotifications': pushNotifications,
          if (theme != null) 'theme': theme,
          if (language != null) 'language': language,
        },
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Update preferences error: $e');
      rethrow;
    }
  }

  /// Upload profile image
  Future<UserModel> uploadProfileImage(String filePath) async {
    try {
      final response = await _apiClient.uploadFile(
        ApiConstants.uploadProfileImage,
        filePath,
        onUploadProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          debugPrint('📤 Profile Image Upload Progress: $progress%');
        },
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Upload profile image error: $e');
      rethrow;
    }
  }

  /// Delete profile image
  Future<UserModel> deleteProfileImage() async {
    try {
      final response = await _apiClient.delete(ApiConstants.deleteProfileImage);
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('❌ Delete profile image error: $e');
      rethrow;
    }
  }
}
