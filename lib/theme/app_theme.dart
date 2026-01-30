import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Centralized theme configuration for the app.
class AppTheme {
  AppTheme._();

  /// Light theme configuration.
  static ThemeData get light => ThemeData(
        colorScheme: const ColorScheme.light(
          primary: AppColors.primaryLight,
          onPrimary: Colors.white,
          secondary: AppColors.successLight,
          onSecondary: Colors.white,
          tertiary: AppColors.infoLight,
          onTertiary: Colors.white,
          error: AppColors.errorLight,
          onError: Colors.white,
          surface: AppColors.surfaceLight,
          onSurface: AppColors.onSurfaceLight,
          onSurfaceVariant: AppColors.onSurfaceVariantLight,
          surfaceContainerHighest: AppColors.surfaceContainerHighestLight,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: AppColors.onSurfaceLight.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.onSurfaceLight,
        ),
        scaffoldBackgroundColor: AppColors.backgroundLight,
      );

  /// Dark theme configuration.
  static ThemeData get dark => ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryDark,
          onPrimary: AppColors.onSurfaceLight,
          secondary: AppColors.successDark,
          onSecondary: AppColors.onSurfaceLight,
          tertiary: AppColors.infoDark,
          onTertiary: AppColors.onSurfaceLight,
          error: AppColors.errorDark,
          onError: AppColors.onSurfaceLight,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.onSurfaceDark,
          onSurfaceVariant: AppColors.onSurfaceVariantDark,
          surfaceContainerHighest: AppColors.surfaceContainerHighestDark,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: AppColors.onSurfaceDark.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          color: AppColors.surfaceDark,
          surfaceTintColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.onSurfaceDark,
        ),
        scaffoldBackgroundColor: AppColors.backgroundDark,
      );
}
