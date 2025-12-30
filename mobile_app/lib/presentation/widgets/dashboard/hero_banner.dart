import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/constants/asset_constants.dart';

/// Hero Banner Widget
///
/// Displays a welcome banner with background image matching the web dashboard.
/// Features:
/// - Background image with dark overlay (40% opacity)
/// - Personalized greeting with user name
/// - Motivational subtitle
/// - Responsive height (200dp mobile, 250dp tablet, 300dp desktop)
/// - Gradient overlay for better text readability
///
/// Usage:
/// ```dart
/// HeroBanner(
///   userName: 'Ravi',
///   backgroundImage: 'assets/images/hero.jpg',
/// )
/// ```
///
/// @author Cricket Analysis Team
/// @version 2.0.0 - Matches web dashboard design
class HeroBanner extends StatelessWidget {
  /// User's display name for personalized greeting
  final String userName;

  /// Path to background image asset
  /// Default: Uses AssetConstants.heroBanner from web dashboard
  final String backgroundImage;

  /// Custom subtitle text
  /// Default: 'Track your progress, improve your game'
  final String? subtitle;

  /// Custom height override (if null, uses responsive default)
  final double? height;

  const HeroBanner({
    super.key,
    required this.userName,
    this.backgroundImage = AssetConstants.heroBanner,
    this.subtitle,
    this.height,
  });

  /// Get responsive height based on screen width
  ///
  /// Mobile (<600dp): 200dp
  /// Tablet (600-900dp): 250dp
  /// Desktop (>900dp): 300dp
  double _getResponsiveHeight(BuildContext context) {
    if (height != null) return height!;

    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 200.0;
    if (width < 900) return 250.0;
    return 300.0;
  }

  @override
  Widget build(BuildContext context) {
    final bannerHeight = _getResponsiveHeight(context);
    final isTabletOrLarger = MediaQuery.of(context).size.width >= 600;

    return Container(
      height: bannerHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(backgroundImage),
          fit: BoxFit.cover,
          // Fallback to gradient if image not found
          onError: (exception, stackTrace) {
            debugPrint('Hero banner image not found: $backgroundImage');
          },
        ),
      ),
      child: Container(
        // Dark overlay for text readability (40% opacity)
        decoration: BoxDecoration(
          color: AppColors.overlayDark,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withAlpha((0.3 * 255).round()),
              Colors.black.withAlpha((0.5 * 255).round()),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTabletOrLarger ? 32.0 : 24.0,
              vertical: 24.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome greeting with user name
                Text(
                  'Welcome back, $userName!',
                  style: isTabletOrLarger
                      ? TextStyles.h1.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 36,
                        )
                      : TextStyles.h1.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                ),
                const SizedBox(height: 8),

                // Subtitle text
                Text(
                  subtitle ?? 'Track your progress, improve your game',
                  style: isTabletOrLarger
                      ? TextStyles.h3.copyWith(
                          color: Colors.white.withAlpha((0.9 * 255).round()),
                          fontWeight: FontWeight.w400,
                        )
                      : TextStyles.body1.copyWith(
                          color: Colors.white.withAlpha((0.9 * 255).round()),
                          fontSize: 16,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fallback Hero Banner (No Image)
///
/// Use when no background image is available.
/// Shows gradient background instead of image.
class HeroBannerGradient extends StatelessWidget {
  final String userName;
  final String? subtitle;
  final double? height;

  const HeroBannerGradient({
    super.key,
    required this.userName,
    this.subtitle,
    this.height,
  });

  double _getResponsiveHeight(BuildContext context) {
    if (height != null) return height!;

    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 200.0;
    if (width < 900) return 250.0;
    return 300.0;
  }

  @override
  Widget build(BuildContext context) {
    final bannerHeight = _getResponsiveHeight(context);
    final isTabletOrLarger = MediaQuery.of(context).size.width >= 600;

    return Container(
      height: bannerHeight,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTabletOrLarger ? 32.0 : 24.0,
            vertical: 24.0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome greeting
              Text(
                'Welcome back, $userName!',
                style: isTabletOrLarger
                    ? TextStyles.h1.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 36,
                      )
                    : TextStyles.h1.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                subtitle ?? 'Track your progress, improve your game',
                style: isTabletOrLarger
                    ? TextStyles.h3.copyWith(
                        color: Colors.white.withAlpha((0.9 * 255).round()),
                        fontWeight: FontWeight.w400,
                      )
                    : TextStyles.body1.copyWith(
                        color: Colors.white.withAlpha((0.9 * 255).round()),
                        fontSize: 16,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
