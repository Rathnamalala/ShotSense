import 'package:flutter/material.dart';

/// App Color Palette
///
/// Following Material Design color system and web dashboard colors.
/// All colors are matched with the web application for consistent branding.
///
/// Color naming convention: [purpose][shade/variant]
/// Example: primaryColor, primaryDark, primaryLight
///
/// @author Cricket Analysis Team
/// @version 2.0.0 - Updated to match web dashboard
class AppColors {
  // Prevent instantiation
  AppColors._();

  // ============================================================================
  // PRIMARY COLORS (Cricket Brand - Dark Green)
  // Web: cricket-primary #2d5a2d
  // ============================================================================

  /// Main brand color - Dark green from web dashboard
  ///
  /// Used for: Primary buttons, AppBar, key UI elements, Drive shots
  /// Web equivalent: cricket-primary, bg-cricket-primary
  static const Color primary = Color(0xFF2D5A2D);

  /// Darker shade of primary color
  ///
  /// Used for: Hover states, pressed states, dark mode
  /// Web equivalent: cricket-primary-dark
  static const Color primaryDark = Color(0xFF1F3F1F);

  /// Lighter shade of primary color
  ///
  /// Used for: Backgrounds, disabled states
  /// Web equivalent: cricket-primary-light
  static const Color primaryLight = Color(0xFF3D7A3D);

  /// Very light primary for backgrounds (10% opacity)
  ///
  /// Used for: Card backgrounds, subtle highlights
  static const Color primaryLightest = Color(0xFFE8F5E8);

  // ============================================================================
  // SECONDARY COLORS
  // Web: Blue accent #3b82f6
  // ============================================================================

  /// Secondary accent color - Blue
  ///
  /// Used for: Pull shots, secondary buttons, links
  /// Web equivalent: bg-blue-500
  static const Color secondary = Color(0xFF3B82F6);

  /// Darker secondary
  static const Color secondaryDark = Color(0xFF2563EB);

  /// Lighter secondary
  static const Color secondaryLight = Color(0xFF60A5FA);

  // ============================================================================
  // SHOT TYPE COLORS (Matching Web Dashboard)
  // Web: Defined in ProgressChart.tsx lines 254-285
  // ============================================================================

  /// Pull Shot - Blue
  /// Web: stroke="#3b82f6"
  static const Color pullShot = Color(0xFF3B82F6);

  /// Drive - Dark Green (Primary)
  /// Web: stroke="#2d5a2d"
  static const Color drive = Color(0xFF2D5A2D);

  /// Leg Glance - Green
  /// Web: stroke="#10b981"
  static const Color legGlance = Color(0xFF10B981);

  /// Sweep Shot - Red
  /// Web: stroke="#ef4444"
  static const Color sweepShot = Color(0xFFEF4444);

  /// Cover Drive - Cyan (fallback)
  static const Color coverDrive = Color(0xFF0EA5E9);

  /// Cut Shot - Orange (fallback)
  static const Color cutShot = Color(0xFFF97316);

  /// Hook Shot - Pink (fallback)
  static const Color hookShot = Color(0xFFEC4899);

  /// Defensive - Brown (fallback)
  static const Color defensive = Color(0xFF78716C);

  /// Shot type colors map for dynamic lookup
  ///
  /// Matches AppConstants.shotTypeColors but with web colors
  static const Map<String, Color> shotTypeColors = {
    'Pull Shot': pullShot,
    'Drive': drive,
    'Leg Glance': legGlance,
    'Sweep Shot': sweepShot,
    'Cover Drive': coverDrive,
    'Cut Shot': cutShot,
    'Hook Shot': hookShot,
    'Defensive': defensive,
    'Straight Drive': drive,
    'Square Cut': cutShot,
  };

  // ============================================================================
  // SEMANTIC COLORS (Score-based)
  // Web: Badge colors in FilterableAnalysesList.tsx lines 274-280
  // ============================================================================

  /// Excellent score (90+)
  /// Web: bg-green-100 text-green-800
  static const Color scoreExcellent = Color(0xFF10B981);

  /// Good score (80-89)
  /// Web: bg-blue-100 text-blue-800
  static const Color scoreGood = Color(0xFF3B82F6);

  /// Average score (70-79)
  /// Web: bg-amber-100 text-amber-800
  static const Color scoreAverage = Color(0xFFF59E0B);

  /// Fair score (60-69)
  /// Web: bg-orange-100 text-orange-800
  static const Color scoreFair = Color(0xFFF97316);

  /// Poor score (<60)
  /// Web: bg-red-100 text-red-800
  static const Color scorePoor = Color(0xFFEF4444);

  /// Get score color based on value
  ///
  /// @param score The score value (0-100)
  /// @return Color corresponding to score range
  static Color getScoreColor(double score) {
    if (score >= 90) return scoreExcellent;
    if (score >= 80) return scoreGood;
    if (score >= 70) return scoreAverage;
    if (score >= 60) return scoreFair;
    return scorePoor;
  }

  // ============================================================================
  // NEUTRAL COLORS (Gray Scale)
  // Web: Tailwind CSS gray palette
  // ============================================================================

  /// Background color for app
  /// Web: bg-gray-50
  static const Color background = Color(0xFFF9FAFB);

  /// Surface color for cards
  /// Web: bg-white
  static const Color surface = Colors.white;

  /// Border colors
  /// Web: border-gray-100, border-gray-200, border-gray-300
  static const Color borderLight = Color(0xFFF3F4F6); // gray-100
  static const Color border = Color(0xFFE5E7EB); // gray-200
  static const Color borderDark = Color(0xFFD1D5DB); // gray-300

  /// Text colors
  /// Web: text-gray-900, text-gray-600, text-gray-500
  static const Color textPrimary = Color(0xFF111827); // gray-900
  static const Color textSecondary = Color(0xFF4B5563); // gray-600
  static const Color textTertiary = Color(0xFF6B7280); // gray-500
  static const Color textDisabled = Color(0xFF9CA3AF); // gray-400

  /// Divider color
  static const Color divider = Color(0xFFE5E7EB);

  // ============================================================================
  // DARK THEME COLORS
  // ============================================================================

  /// Dark theme background
  /// Web: bg-gray-900
  static const Color backgroundDark = Color(0xFF111827);

  /// Dark theme surface (cards, elevated elements)
  /// Web: bg-gray-800
  static const Color surfaceDark = Color(0xFF1F2937);

  /// Dark theme text colors
  static const Color textPrimaryDark = Color(0xFFF9FAFB); // gray-50
  static const Color textSecondaryDark = Color(0xFF9CA3AF); // gray-400
  static const Color textTertiaryDark = Color(0xFF6B7280); // gray-500

  /// Dark theme border colors
  static const Color borderDark2 = Color(0xFF374151); // gray-700

  // ============================================================================
  // THEME COMPATIBILITY ALIASES
  // For backward compatibility with existing theme file
  // ============================================================================

  /// Light theme aliases (map to main colors)
  static const Color surfaceLight = surface;
  static const Color backgroundLight = background;
  static const Color textPrimaryLight = textPrimary;
  static const Color textSecondaryLight = textSecondary;
  static const Color textTertiaryLight = textTertiary;

  /// Grayscale aliases for theme compatibility
  static const Color greyLight = borderLight;
  static const Color greyDark = borderDark;

  /// Black and white constants
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // ============================================================================
  // STATUS COLORS
  // ============================================================================

  /// Success color
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color successDark = Color(0xFF059669);

  /// Warning color
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFD97706);

  /// Error color
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFDC2626);

  /// Info color
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);
  static const Color infoDark = Color(0xFF2563EB);

  // ============================================================================
  // CHART COLORS (For Progress Visualization)
  // Web: Chart colors from ProgressChart.tsx
  // ============================================================================

  /// Technique score line - Blue
  static const Color chartTechnique = Color(0xFF3B82F6);

  /// Power score line - Orange
  static const Color chartPower = Color(0xFFF97316);

  /// Timing score line - Green
  static const Color chartTiming = Color(0xFF10B981);

  /// Balance score line - Purple
  static const Color chartBalance = Color(0xFF8B5CF6);

  /// Accuracy score line - Pink
  static const Color chartAccuracy = Color(0xFFEC4899);

  /// Chart colors list for iteration
  static const List<Color> chartColors = [
    chartTechnique,
    chartPower,
    chartTiming,
    chartBalance,
    chartAccuracy,
  ];

  // ============================================================================
  // OVERLAY COLORS
  // ============================================================================

  /// Dark overlay for hero banners (40% opacity)
  /// Web: bg-black bg-opacity-40
  static const Color overlayDark = Color(0x66000000);

  /// Light overlay (20% opacity)
  static const Color overlayLight = Color(0x33FFFFFF);

  /// Modal overlay
  static const Color overlayModal = Color(0x80000000);

  // ============================================================================
  // SHADOW COLORS
  // ============================================================================

  /// Card shadow - 5% black opacity
  /// Web: shadow-sm with black opacity
  static Color get cardShadow => Colors.black.withAlpha((0.05 * 255).round());

  /// Elevated shadow - 10% black opacity
  static Color get elevatedShadow =>
      Colors.black.withAlpha((0.10 * 255).round());

  /// Primary shadow - 30% primary color opacity
  static Color get primaryShadow => primary.withAlpha((0.30 * 255).round());

  // ============================================================================
  // GRADIENT DEFINITIONS
  // ============================================================================

  /// Primary gradient for hero sections
  /// Web: gradient from primary to primaryLight
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Secondary gradient
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Score gradient (green to light green)
  static const LinearGradient scoreGradient = LinearGradient(
    colors: [scoreExcellent, legGlance],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get shot type color by name, with fallback
  ///
  /// @param shotType The shot type name (e.g., "Pull Shot")
  /// @param fallback Optional fallback color if shotType not found
  /// @return Color for the shot type or fallback/primary color
  static Color getShotTypeColor(String? shotType, {Color? fallback}) {
    if (shotType == null) return fallback ?? primary;
    return shotTypeColors[shotType] ?? fallback ?? primary;
  }

  /// Get status color for analysis status
  ///
  /// @param status Status string (completed, processing, failed, pending)
  /// @return Color corresponding to status
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return success;
      case 'processing':
        return info;
      case 'failed':
        return error;
      case 'pending':
        return warning;
      default:
        return textSecondary;
    }
  }

  /// Get score badge background color with opacity
  ///
  /// @param score Score value (0-100)
  /// @return Color with 10% opacity for badge background
  static Color getScoreBadgeBackground(double score) {
    return getScoreColor(score).withAlpha((0.1 * 255).round());
  }

  /// Get score badge text color
  ///
  /// @param score Score value (0-100)
  /// @return Darker version of score color for text
  static Color getScoreBadgeText(double score) {
    if (score >= 90) return const Color(0xFF047857); // green-700
    if (score >= 80) return const Color(0xFF1D4ED8); // blue-700
    if (score >= 70) return const Color(0xFFB45309); // amber-700
    if (score >= 60) return const Color(0xFFC2410C); // orange-700
    return const Color(0xFFB91C1C); // red-700
  }

  /// Check if color is dark (for determining text color)
  ///
  /// @param color Color to check
  /// @return true if color is dark, false if light
  static bool isDark(Color color) {
    final double relativeLuminance = color.computeLuminance();
    return relativeLuminance < 0.5;
  }

  /// Get contrasting text color for a background color
  ///
  /// @param backgroundColor Background color
  /// @return White or black text color for best contrast
  static Color getContrastingTextColor(Color backgroundColor) {
    return isDark(backgroundColor) ? Colors.white : textPrimary;
  }
}
