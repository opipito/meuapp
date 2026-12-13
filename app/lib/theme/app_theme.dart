import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF0D0D0D);
  static const Color backgroundElevated = Color(0xFF1A1A1A);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color backgroundCard = Color(0xFF222222);
  static const Color surfaceVariant = Color(0xFF2D2D2D);
  static const Color border = Color(0xFF333333);

  static const Color accentBlue = Color(0xFF1D7AFC);
  static const Color liveBlue = accentBlue;

  static const Color secondary = Color(0xFFF5F5F5);
  static const Color onSecondary = Color(0xFF111111);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textTertiary = Color(0xFF808080);
  static const Color textDisabled = Color(0xFF4D4D4D);

  static const Color focusBorder = accentBlue;
  static const Color focusBackground = Color(0x261D7AFC);

  static const Color imdbBadge = Color(0xFFF5C518);
  static const Color tmdbBadge = Color(0xFF01B4E4);
  static const Color ratingBadge = Color(0xFFFFD700);
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFCF6679);
  static const Color liveBadge = Color(0xFFE53935);

  static const Color classLivre = Color(0xFF0C9447);
  static const Color class10 = Color(0xFF0072CE);
  static const Color class12 = Color(0xFFFBC115);
  static const Color class14 = Color(0xFFF58220);
  static const Color class16 = Color(0xFFD9232E);
  static const Color class18 = Color(0xFF111111);

  static Color certificationColor(String? rating) {
    switch ((rating ?? '').trim().toUpperCase()) {
      case 'L':
      case 'LIVRE':
        return classLivre;
      case '10':
        return class10;
      case '12':
        return class12;
      case '14':
        return class14;
      case '16':
        return class16;
      case '18':
        return class18;
      default:
        return classLivre;
    }
  }
}

class AppSizes {
  static const double posterWidth = 148.0;
  static const double posterHeight = 220.0;
  static const double posterExpandedWidth = 310.0;
  static const double posterRadius = 12.0;

  static const double continueWatchingWidth = 280.0;
  static const double continueWatchingHeight = 158.0;
  static const double continueWatchingRadius = 12.0;

  static const double backdropWidth = 340.0;
  static const double backdropHeight = 192.0;
  static const double backdropRadius = 16.0;

  static const double episodeWidth = 340.0;
  static const double episodeHeight = 215.0;
  static const double episodeRadius = 16.0;

  static const double heroHeight = 420.0;
  static const double heroLogoMaxHeight = 96.0;
  static const double heroLogoMinWidth = 120.0;
  static const double heroLogoMaxWidth = 340.0;

  static const double sidebarCollapsedWidth = 72.0;
  static const double sidebarExpandedWidth = 216.0;
  static const double sidebarItemHeight = 52.0;
  static const double sidebarIconSize = 23.0;
  static const double sidebarActiveCircle = 36.0;

  static const double focusBorderWidth = 2.5;
  static const double focusScale = 1.02;
}

class AppSpacing {
  static const double screenHorizontal = 48.0;
  static const double screenHorizontalCompact = 16.0;
  static const double rowGap = 24.0;
  static const double headerBottom = 12.0;
  static const double itemGap = 14.0;
}

class AppTypography {
  static const String fontFamily = 'Inter';

  static const TextStyle heroTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.15,
  );

  static const TextStyle rowTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle synopsis = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.5,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle metadata = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        strokeCap: StrokeCap.round,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentBlue,
        secondary: AppColors.accentBlue,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(5.0),
        radius: const Radius.circular(6),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return AppColors.textSecondary.withValues(alpha: 0.55);
          }
          return AppColors.textSecondary.withValues(alpha: 0.28);
        }),
        trackColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      fontFamily: AppTypography.fontFamily,
      useMaterial3: true,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      splashColor: Colors.white10,
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return AppColors.focusBackground;
            }
            return null;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(
                color: AppColors.focusBorder,
                width: AppSizes.focusBorderWidth,
              );
            }
            return BorderSide.none;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return Colors.white12;
            }
            return null;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(
                color: AppColors.focusBorder,
                width: AppSizes.focusBorderWidth,
              );
            }
            return BorderSide.none;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}
