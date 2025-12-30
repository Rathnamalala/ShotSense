/// API Constants and Endpoints
class ApiConstants {
  // Base URL - Change this to your backend URL
  // Use 10.0.2.2 for Android emulator to access host machine's localhost
  static const String baseUrl = 'http://10.0.2.2:5000';

  // Timeouts - Reduced to prevent UI freezing
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30); // Reduced from 120s
  static const Duration sendTimeout = Duration(seconds: 30); // Reduced from 60s

  // API Endpoints

  // Authentication
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String logout = '/api/auth/logout';
  static const String refresh = '/api/auth/refresh';
  static const String me = '/api/auth/me';
  static const String profile = '/api/auth/profile';
  static const String updateProfile = '/api/auth/profile';
  static const String changePassword = '/api/auth/change-password';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerificationEmail = '/api/auth/resend-verification';

  // Analysis
  static const String analysisUpload = '/api/analysis/upload';
  static const String analysisBase = '/api/analysis';
  static String analysesList(String userId) => '/api/analysis/user/$userId';
  static String analysisById(String id) => '/api/analysis/$id';
  static String analysisDetail(String id) => '/api/analysis/$id';
  static String analysisImage(String id) => '/api/analysis/$id/image';
  static String geminiFeedback(String id) => '/api/analysis/$id/gemini-feedback';
  static String toggleFavorite(String id) => '/api/analysis/$id/favorite';
  static String rateAnalysis(String id) => '/api/analysis/$id/rate';

  // User
  static const String userProfile = '/api/users/profile';
  static const String userStats = '/api/users/stats';
  static const String updateCricketProfile = '/api/users/cricket-profile';
  static const String updatePreferences = '/api/users/preferences';
  static const String uploadProfileImage = '/api/users/profile-image';
  static const String deleteProfileImage = '/api/users/profile-image';

  // Analytics
  static String userDashboard(String userId) => '/api/analytics/user/$userId/dashboard';
  static String shotAnalytics(String userId) => '/api/analytics/user/$userId/shot-analytics';
  static String timeAnalytics(String userId) => '/api/analytics/user/$userId/time-analytics';
  static String shotComparison(String userId) => '/api/analytics/user/$userId/shot-comparison';
  static String userSummary(String userId) => '/api/analytics/user/$userId/summary';
  static String performanceTrends(String userId) => '/api/analytics/user/$userId/performance-trends';
  static const String leaderboard = '/api/analytics/leaderboard';
  static const String globalStats = '/api/analytics/global-stats';

  // Legacy analytics endpoints
  static const String analyticsProgress = '/api/analytics/progress';
  static const String analyticsTrends = '/api/analytics/trends';
  static const String statistics = '/api/analytics/statistics';

  // Shots
  static const String shots = '/api/shots';
  static String shotByType(String type) => '/api/shots/$type';

  // Health
  static const String health = '/api/health';
}
