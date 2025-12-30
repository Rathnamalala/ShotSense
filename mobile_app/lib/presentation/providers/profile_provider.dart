import 'package:flutter/foundation.dart';
import '../../data/datasources/remote/api_client.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/api_constants.dart';

/// Profile Provider
/// Manages user profile data and operations
class ProfileProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  // State
  UserModel? _user;
  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;

  /// Fetch user profile
  Future<void> fetchProfile() async {
    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.get(ApiConstants.profile);

      _user = UserModel.fromJson(response.data['user']);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _setError('Failed to fetch profile');
      _isLoading = false;
      debugPrint('Fetch profile error: $e');
      notifyListeners();
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? country,
    String? bio,
    DateTime? dateOfBirth,
    String? gender,
  }) async {
    _isUpdating = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.put(
        ApiConstants.updateProfile,
        data: {
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
          if (phone != null) 'phone': phone,
          if (country != null) 'country': country,
          if (bio != null) 'bio': bio,
          if (dateOfBirth != null) 'date_of_birth': dateOfBirth.toIso8601String(),
          if (gender != null) 'gender': gender,
        },
      );

      _user = UserModel.fromJson(response.data['user']);

      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update profile');
      _isUpdating = false;
      debugPrint('Update profile error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Update cricket profile
  Future<bool> updateCricketProfile({
    String? position,
    String? battingStyle,
    String? bowlingStyle,
    int? yearsPlaying,
    String? teamName,
    String? coachName,
    List<String>? goals,
    List<String>? strengths,
    List<String>? weaknesses,
  }) async {
    _isUpdating = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.put(
        ApiConstants.updateCricketProfile,
        data: {
          if (position != null) 'position': position,
          if (battingStyle != null) 'batting_style': battingStyle,
          if (bowlingStyle != null) 'bowling_style': bowlingStyle,
          if (yearsPlaying != null) 'years_playing': yearsPlaying,
          if (teamName != null) 'team_name': teamName,
          if (coachName != null) 'coach_name': coachName,
          if (goals != null) 'goals': goals,
          if (strengths != null) 'strengths': strengths,
          if (weaknesses != null) 'weaknesses': weaknesses,
        },
      );

      _user = UserModel.fromJson(response.data['user']);

      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update cricket profile');
      _isUpdating = false;
      debugPrint('Update cricket profile error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Update preferences
  Future<bool> updatePreferences({
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? analysisAutoSave,
    String? preferredFeedbackDetail,
    String? theme,
    String? language,
    String? timezone,
  }) async {
    _isUpdating = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.put(
        ApiConstants.updatePreferences,
        data: {
          if (notificationsEnabled != null) 'notifications_enabled': notificationsEnabled,
          if (emailNotifications != null) 'email_notifications': emailNotifications,
          if (analysisAutoSave != null) 'analysis_auto_save': analysisAutoSave,
          if (preferredFeedbackDetail != null) 'preferred_feedback_detail': preferredFeedbackDetail,
          if (theme != null) 'theme': theme,
          if (language != null) 'language': language,
          if (timezone != null) 'timezone': timezone,
        },
      );

      _user = UserModel.fromJson(response.data['user']);

      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update preferences');
      _isUpdating = false;
      debugPrint('Update preferences error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Upload profile image
  Future<bool> uploadProfileImage(String imagePath) async {
    _isUpdating = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.uploadFile(
        ApiConstants.uploadProfileImage,
        imagePath,
      );

      _user = UserModel.fromJson(response.data['user']);

      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to upload profile image');
      _isUpdating = false;
      debugPrint('Upload profile image error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Delete profile image
  Future<bool> deleteProfileImage() async {
    _isUpdating = true;
    _clearError();
    notifyListeners();

    try {
      final response = await _apiClient.delete(ApiConstants.deleteProfileImage);

      _user = UserModel.fromJson(response.data['user']);

      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete profile image');
      _isUpdating = false;
      debugPrint('Delete profile image error: $e');
      notifyListeners();
      return false;
    }
  }

  /// Set user (from auth provider)
  void setUser(UserModel? user) {
    _user = user;
    notifyListeners();
  }

  /// Clear user data
  void clearUser() {
    _user = null;
    notifyListeners();
  }

  /// Refresh profile
  Future<void> refreshProfile() async {
    await fetchProfile();
  }

  // Private helper methods
  void _setError(String? error) {
    _errorMessage = error;
  }

  void _clearError() {
    _errorMessage = null;
  }

}
