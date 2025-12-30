/// Application Constants
class AppConstants {
  // App Information
  static const String appName = 'Cricket Analysis';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-powered cricket batting analysis';

  // Storage Keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyThemeMode = 'theme_mode';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyBiometricEnabled = 'biometric_enabled';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;

  // File Upload
  static const int maxImageSizeBytes = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const int imageQuality = 85; // For compression

  // Pagination
  static const int analysesPerPage = 20;
  static const int historyLoadMoreThreshold = 5; // Load more when 5 items from end

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Debounce
  static const Duration searchDebounce = Duration(milliseconds: 500);

  // Cache Duration
  static const Duration cacheValidDuration = Duration(hours: 24);

  // Toast Duration
  static const Duration toastShortDuration = Duration(seconds: 2);
  static const Duration toastLongDuration = Duration(seconds: 4);

  // Regex Patterns
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp passwordRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{8,}$',
  );

  // Error Messages
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String authError = 'Authentication failed. Please login again.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String noInternetError = 'No internet connection.';
  static const String timeoutError = 'Request timeout. Please try again.';

  // Success Messages
  static const String loginSuccess = 'Login successful';
  static const String registerSuccess = 'Registration successful';
  static const String uploadSuccess = 'Image uploaded successfully';
  static const String profileUpdateSuccess = 'Profile updated successfully';
  static const String passwordChangeSuccess = 'Password changed successfully';

  // Image Analysis States
  static const String stateUploading = 'uploading';
  static const String stateAnalyzing = 'analyzing';
  static const String stateCompleted = 'completed';
  static const String stateFailed = 'failed';

  // Shot Categories
  static const List<String> shotCategories = [
    'Front_Foot',
    'Back_Foot',
    'Neutral',
    'Other',
  ];

  // Playing Levels
  static const List<String> playingLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Professional',
  ];

  // Batting Styles
  static const List<String> battingStyles = [
    'Right-hand bat',
    'Left-hand bat',
  ];

  // Shot Type Colors (for consistent UI coloring across the app)
  static const Map<String, int> shotTypeColors = {
    'Drive': 0xFF4CAF50,          // Green
    'Pull Shot': 0xFF2196F3,      // Blue
    'Cut Shot': 0xFFFF9800,       // Orange
    'Leg Glance': 0xFF9C27B0,     // Purple
    'Sweep': 0xFFF44336,          // Red
    'Hook Shot': 0xFFE91E63,      // Pink
    'Cover Drive': 0xFF00BCD4,    // Cyan
    'Defensive': 0xFF795548,      // Brown
    'Square Cut': 0xFFFF5722,     // Deep Orange
    'Straight Drive': 0xFF4CAF50, // Green (same as Drive)
  };

  // Default colors for dynamic shot types (when shot type not in predefined map)
  static const List<int> defaultShotColors = [
    0xFF3B82F6, // Blue
    0xFF2D5A2D, // Dark Green
    0xFF10B981, // Green
    0xFFEF4444, // Red
    0xFFFF9800, // Orange
    0xFF9C27B0, // Purple
    0xFF00BCD4, // Cyan
    0xFFE91E63, // Pink
    0xFF795548, // Brown
    0xFFFF5722, // Deep Orange
  ];
}
