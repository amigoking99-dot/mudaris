// lib/core/theme/app_theme.dart
//
// Themes are built by pure functions of (brightness, highContrast) so we can
// switch at runtime without a rebuild hazard. All themes use NotoNaskhArabic
// which is hinted and legible at small sizes — critical for low-vision users.

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light({bool highContrast = false}) {
    final bg = highContrast ? AppColors.hcBackground : AppColors.background;
    final sur = highContrast ? AppColors.hcSurface : AppColors.surface;
    final onSur = highContrast ? AppColors.hcOnSurface : AppColors.onSurface;
    final pri = highContrast ? AppColors.hcPrimary : AppColors.primary;
    final priFg = highContrast ? AppColors.hcPrimaryFg : AppColors.primaryFg;

    return _build(
      brightness: Brightness.light,
      background: bg,
      surface: sur,
      onSurface: onSur,
      primary: pri,
      primaryFg: priFg,
      highContrast: highContrast,
    );
  }

  static ThemeData dark({bool highContrast = false}) {
    final bg = highContrast ? AppColors.hcBackground : AppColors.dkBackground;
    final sur = highContrast ? AppColors.hcSurface : AppColors.dkSurface;
    final onSur = highContrast ? AppColors.hcOnSurface : AppColors.dkOnSurface;
    final pri = highContrast ? AppColors.hcPrimary : AppColors.dkPrimary;
    final priFg = highContrast ? AppColors.hcPrimaryFg : AppColors.dkPrimaryFg;

    return _build(
      brightness: Brightness.dark,
      background: bg,
      surface: sur,
      onSurface: onSur,
      primary: pri,
      primaryFg: priFg,
      highContrast: highContrast,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
    required Color primary,
    required Color primaryFg,
    required bool highContrast,
  }) {
    final outlineWidth = highContrast ? 4.0 : AppSizes.focusOutlineWidth;

    final textTheme = const TextTheme(
      displayLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(fontSize: AppSizes.textXl, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: AppSizes.textLg, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: AppSizes.textMd, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: AppSizes.textLg, height: 1.6),
      bodyMedium: TextStyle(fontSize: AppSizes.textMd, height: 1.5),
      labelLarge: TextStyle(fontSize: AppSizes.textMd, fontWeight: FontWeight.w600),
    ).apply(
      fontFamily: 'NotoNaskhArabic',
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      fontFamily: 'NotoNaskhArabic',
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: primaryFg,
        secondary: AppColors.accent,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: onSurface,
        error: AppColors.error,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTapTarget, AppSizes.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.s5, vertical: AppSizes.s4,
          ),
          textStyle: const TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: AppSizes.textLg,
            fontWeight: FontWeight.w700,
          ),
          backgroundColor: primary,
          foregroundColor: primaryFg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTapTarget, AppSizes.minTapTarget),
          side: BorderSide(color: onSurface, width: 2),
          foregroundColor: onSurface,
        ),
      ),
      focusColor: AppColors.focusOutline,
      // Explicit focus outline (critical for keyboard/switch users).
      inputDecorationTheme: InputDecorationTheme(
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.focusOutline,
            width: outlineWidth,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        titleTextStyle: TextStyle(
          fontFamily: 'NotoNaskhArabic',
          fontSize: AppSizes.textLg,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: highContrast ? 0 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          side: highContrast
              ? BorderSide(color: onSurface, width: 2)
              : BorderSide.none,
        ),
      ),
    );
  }
}
