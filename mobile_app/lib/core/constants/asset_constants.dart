/// Asset Constants
///
/// Central location for all asset paths used in the app.
/// Matches assets from the web dashboard for consistent branding.
///
/// Usage:
/// ```dart
/// Image.asset(AssetConstants.logo)
/// SvgPicture.asset(AssetConstants.loginIllustration)
/// ```
///
/// @author Cricket Analysis Team
/// @version 2.0.0 - Synced with web assets
class AssetConstants {
  // Prevent instantiation
  AssetConstants._();

  // ============================================================================
  // LOGOS
  // ============================================================================

  /// Main cricket logo (PNG, 122KB)
  /// Use for splash screen, app bar, branding
  static const String cricketLogo = 'assets/images/logo/cricketlogo.png';

  /// App name logo (PNG, 11KB)
  /// Cricket Analysis text logo
  static const String nameLogo = 'assets/images/logo/name.png';

  /// Main logo (SVG)
  /// Scalable vector version
  static const String logoSvg = 'assets/images/logo/logo.svg';

  /// White logo variant (SVG)
  /// Use on dark backgrounds
  static const String logoWhiteSvg = 'assets/images/logo/logo-white.svg';

  /// Favicon (PNG, 3.2KB)
  /// Small icon for notifications
  static const String favicon = 'assets/images/logo/favicon.png';

  /// App icon 192x192 (PNG, 6.9KB)
  /// Use for Android adaptive icon
  static const String logo192 = 'assets/images/logo/logo192.png';

  /// App icon 512x512 (PNG, 22KB)
  /// Use for iOS app icon, splash screens
  static const String logo512 = 'assets/images/logo/logo512.png';

  // ============================================================================
  // HERO IMAGES
  // ============================================================================

  /// Hero banner background (JPG, 3.9MB)
  /// Cricket field image for dashboard banner
  static const String heroBanner = 'assets/images/hero.jpg';

  // ============================================================================
  // AUTH ILLUSTRATIONS (SVG)
  // ============================================================================

  /// Login screen illustration (33KB)
  static const String loginIllustration = 'assets/images/auth/login.svg';

  /// Register screen illustration (34KB)
  static const String registerIllustration = 'assets/images/auth/register.svg';

  /// Reset password illustration (44KB)
  static const String resetPasswordIllustration = 'assets/images/auth/reset-password.svg';

  /// Auth cover background (36KB)
  static const String authCover = 'assets/images/auth/auth-cover.svg';

  /// User placeholder image (PNG, 1.9KB)
  static const String userPlaceholder = 'assets/images/auth/user.png';

  // ============================================================================
  // ERROR ILLUSTRATIONS (SVG)
  // ============================================================================

  /// 404 Not Found - Light theme (114KB)
  static const String error404Light = 'assets/images/error/404-light.svg';

  /// 404 Not Found - Dark theme (114KB)
  static const String error404Dark = 'assets/images/error/404-dark.svg';

  /// 500 Server Error - Light theme (108KB)
  static const String error500Light = 'assets/images/error/500-light.svg';

  /// 500 Server Error - Dark theme (109KB)
  static const String error500Dark = 'assets/images/error/500-dark.svg';

  // ============================================================================
  // FEATURE ILLUSTRATIONS (SVG)
  // ============================================================================

  /// Features overview illustration (15KB)
  static const String featuresOverview = 'assets/images/illustrations/features_overview.svg';

  /// Coming soon placeholder (13KB)
  static const String comingSoon = 'assets/images/illustrations/coming-soon.svg';

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get error illustration based on error code and theme
  ///
  /// @param errorCode HTTP error code (404, 500, etc.)
  /// @param isDarkMode Whether app is in dark mode
  /// @return Asset path for the error illustration
  static String getErrorIllustration(int errorCode, {bool isDarkMode = false}) {
    switch (errorCode) {
      case 404:
        return isDarkMode ? error404Dark : error404Light;
      case 500:
        return isDarkMode ? error500Dark : error500Light;
      default:
        return isDarkMode ? error500Dark : error500Light;
    }
  }

  /// Get logo based on background color
  ///
  /// @param isDarkBackground Whether the background is dark
  /// @return Asset path for the appropriate logo
  static String getAdaptiveLogo({bool isDarkBackground = false}) {
    return isDarkBackground ? logoWhiteSvg : logoSvg;
  }

  /// Get user avatar or placeholder
  ///
  /// @param userAvatarUrl Optional URL to user's avatar
  /// @return User avatar URL or placeholder asset path
  static String getUserAvatar(String? userAvatarUrl) {
    return userAvatarUrl ?? userPlaceholder;
  }

  // ============================================================================
  // ASSET LISTS (for preloading)
  // ============================================================================

  /// All logo assets (for preloading)
  static const List<String> allLogos = [
    cricketLogo,
    nameLogo,
    logoSvg,
    logoWhiteSvg,
    favicon,
    logo192,
    logo512,
  ];

  /// All auth illustrations (for preloading auth flow)
  static const List<String> allAuthAssets = [
    loginIllustration,
    registerIllustration,
    resetPasswordIllustration,
    authCover,
    userPlaceholder,
  ];

  /// All error illustrations (for preloading error screens)
  static const List<String> allErrorAssets = [
    error404Light,
    error404Dark,
    error500Light,
    error500Dark,
  ];

  /// Critical assets to preload on app start
  static const List<String> criticalAssets = [
    cricketLogo,
    nameLogo,
    heroBanner,
    userPlaceholder,
  ];
}
