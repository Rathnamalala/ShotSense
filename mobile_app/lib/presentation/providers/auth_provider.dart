import 'package:flutter/foundation.dart';
import '../../data/datasources/local/secure_storage.dart';
import '../../data/datasources/remote/api_client.dart';
import '../../data/models/auth_response_model.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/api_constants.dart';

/// Authentication Provider
/// Manages user authentication state and operations
class AuthProvider with ChangeNotifier {
  final SecureStorageService _storage = SecureStorageService();
  final ApiClient _apiClient = ApiClient();

  // State
  UserModel? _currentUser;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _rememberMe = false;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;

  /// Initialize auth state (check if user is already logged in)
  Future<void> initialize() async {
    _setLoading(true);
    try {
      final accessToken = await _storage.getAccessToken();
      if (accessToken != null) {
        // User has token, fetch profile
        await fetchUserProfile();
      }
    } catch (e) {
      debugPrint('Error initializing auth: $e');
      await logout();
    } finally {
      _setLoading(false);
    }
  }

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
          'remember_me': rememberMe,
        },
      );

      debugPrint('Login response data: ${response.data}');

      final authResponse = AuthResponseModel.fromJson(response.data);

      debugPrint(
          'AuthResponse - success: ${authResponse.success}, isAuthenticated: ${authResponse.isAuthenticated}');
      debugPrint('AccessToken: ${authResponse.accessToken}');
      debugPrint('User: ${authResponse.user}');

      if (authResponse.isAuthenticated) {
        // Save tokens
        await _storage.saveAccessToken(authResponse.accessToken!);
        if (authResponse.refreshToken != null) {
          await _storage.saveRefreshToken(authResponse.refreshToken!);
        }

        // Save password if remember me is enabled
        if (rememberMe) {
          await _storage.savePassword(password);
        }

        // Update state
        _currentUser = authResponse.user;
        _isAuthenticated = true;
        _rememberMe = rememberMe;

        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(authResponse.message);
        _setLoading(false);
        return false;
      }
    } on UnauthorizedException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Login failed. Please try again.');
      _setLoading(false);
      debugPrint('Login error: $e');
      return false;
    }
  }

  /// Register new user
  Future<bool> register({
    required String email,
    required String username,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    String? country,
    String? battingStyle,
    String? playingLevel,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.post(
        ApiConstants.register,
        data: {
          'email': email,
          'username': username,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          if (phone != null) 'phone': phone,
          if (country != null) 'country': country,
          if (battingStyle != null) 'batting_style': battingStyle,
          if (playingLevel != null) 'playing_level': playingLevel,
        },
      );

      final authResponse = AuthResponseModel.fromJson(response.data);

      if (authResponse.isAuthenticated) {
        // Save tokens
        await _storage.saveAccessToken(authResponse.accessToken!);
        if (authResponse.refreshToken != null) {
          await _storage.saveRefreshToken(authResponse.refreshToken!);
        }

        // Update state
        _currentUser = authResponse.user;
        _isAuthenticated = true;

        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(authResponse.message);
        _setLoading(false);
        return false;
      }
    } on ValidationException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Registration failed. Please try again.');
      _setLoading(false);
      debugPrint('Register error: $e');
      return false;
    }
  }

  /// Fetch user profile
  Future<void> fetchUserProfile() async {
    try {
      final response = await _apiClient.get(ApiConstants.profile);

      _currentUser = UserModel.fromJson(response.data['user']);
      _isAuthenticated = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching profile: $e');
      await logout();
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? country,
    String? bio,
    String? dateOfBirth,
    String? gender,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.put(
        ApiConstants.updateProfile,
        data: {
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
          if (phone != null) 'phone': phone,
          if (country != null) 'country': country,
          if (bio != null) 'bio': bio,
          if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
          if (gender != null) 'gender': gender,
        },
      );

      _currentUser = UserModel.fromJson(response.data['user']);
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update profile');
      _setLoading(false);
      debugPrint('Update profile error: $e');
      return false;
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiClient.post(
        ApiConstants.changePassword,
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );

      _setLoading(false);
      return true;
    } on UnauthorizedException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Failed to change password');
      _setLoading(false);
      debugPrint('Change password error: $e');
      return false;
    }
  }

  /// Forgot password - send reset email
  Future<bool> forgotPassword({required String email}) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiClient.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to send reset email');
      _setLoading(false);
      debugPrint('Forgot password error: $e');
      return false;
    }
  }

  /// Reset password with token
  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiClient.post(
        ApiConstants.resetPassword,
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to reset password');
      _setLoading(false);
      debugPrint('Reset password error: $e');
      return false;
    }
  }

  /// Verify email
  Future<bool> verifyEmail({required String token}) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiClient.post(
        ApiConstants.verifyEmail,
        data: {'token': token},
      );

      // Refresh user profile
      await fetchUserProfile();

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to verify email');
      _setLoading(false);
      debugPrint('Verify email error: $e');
      return false;
    }
  }

  /// Resend verification email
  Future<bool> resendVerificationEmail() async {
    _setLoading(true);
    _clearError();

    try {
      await _apiClient.post(ApiConstants.resendVerificationEmail);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to resend verification email');
      _setLoading(false);
      debugPrint('Resend verification error: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _setLoading(true);

    try {
      // Call logout endpoint (optional - just to invalidate token on server)
      try {
        await _apiClient.post(ApiConstants.logout);
      } catch (e) {
        debugPrint('Logout API error (ignored): $e');
      }

      // Clear local storage
      await _storage.deleteAll();

      // Clear state
      _currentUser = null;
      _isAuthenticated = false;
      _rememberMe = false;
      _clearError();

      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Check if token is valid
  Future<bool> isTokenValid() async {
    final token = await _storage.getAccessToken();
    return token != null;
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
