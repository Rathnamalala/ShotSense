/// Storage Keys for Secure Storage and Shared Preferences
class StorageKeys {
  // Secure Storage Keys (for sensitive data)
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userPassword = 'user_password'; // For biometric login

  // Shared Preferences Keys
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String userName = 'user_name';
  static const String userProfileImage = 'user_profile_image';
  static const String themeMode = 'theme_mode';
  static const String isOnboardingComplete = 'is_onboarding_complete';
  static const String isBiometricEnabled = 'is_biometric_enabled';
  static const String isFirstLaunch = 'is_first_launch';
  static const String lastSyncTimestamp = 'last_sync_timestamp';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String selectedLanguage = 'selected_language';

  // Hive Box Names
  static const String analysisBox = 'analysis_box';
  static const String cacheBox = 'cache_box';
  static const String userBox = 'user_box';
}
