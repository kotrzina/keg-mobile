import 'package:flutter/material.dart';

/// Centralized color constants for the app.
///
/// Use these when you need specific colors outside of theme context,
/// or when referencing semantic colors like success/error states.
class AppColors {
  AppColors._();

  // Primary - Amber (beer theme)
  static const Color primaryLight = Color(0xFFF59E0B);
  static const Color primaryDark = Color(0xFFFBBF24);

  // Secondary - Green (success, open state)
  static const Color successLight = Color(0xFF10B981);
  static const Color successDark = Color(0xFF34D399);

  // Tertiary - Blue (info, bluetooth)
  static const Color infoLight = Color(0xFF0EA5E9);
  static const Color infoDark = Color(0xFF38BDF8);

  // Error - Red (error, closed state, low stock)
  static const Color errorLight = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFF87171);

  // Background colors
  static const Color backgroundLight = Color(0xFFFAFAF9);
  static const Color backgroundDark = Color(0xFF0C0A09);

  // Surface colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C1917);

  // On Surface colors
  static const Color onSurfaceLight = Color(0xFF1C1917);
  static const Color onSurfaceDark = Color(0xFFFAFAF9);

  // On Surface Variant colors
  static const Color onSurfaceVariantLight = Color(0xFF57534E);
  static const Color onSurfaceVariantDark = Color(0xFFD6D3D1);

  // Surface Container Highest
  static const Color surfaceContainerHighestLight = Color(0xFFF5F5F4);
  static const Color surfaceContainerHighestDark = Color(0xFF292524);

  /// Get the appropriate primary color for the current brightness.
  static Color primary(Brightness brightness) =>
      brightness == Brightness.light ? primaryLight : primaryDark;

  /// Get the appropriate success color for the current brightness.
  static Color success(Brightness brightness) =>
      brightness == Brightness.light ? successLight : successDark;

  /// Get the appropriate info color for the current brightness.
  static Color info(Brightness brightness) =>
      brightness == Brightness.light ? infoLight : infoDark;

  /// Get the appropriate error color for the current brightness.
  static Color error(Brightness brightness) =>
      brightness == Brightness.light ? errorLight : errorDark;
}
