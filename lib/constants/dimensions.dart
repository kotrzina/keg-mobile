import 'package:flutter/material.dart';

/// Centralized dimension constants for consistent spacing and sizing.
class Dimensions {
  Dimensions._();

  // Border Radius
  static const double borderRadiusCard = 20.0;
  static const double borderRadiusRow = 16.0;
  static const double borderRadiusBadge = 12.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusPill = 24.0;

  // Padding
  static const EdgeInsets paddingCard = EdgeInsets.all(20.0);
  static const EdgeInsets paddingCardLarge = EdgeInsets.all(24.0);
  static const EdgeInsets paddingDialog = EdgeInsets.all(24.0);
  static const EdgeInsets paddingRow =
      EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);

  // Spacing
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 12.0;
  static const double spacingLarge = 16.0;
  static const double spacingXLarge = 20.0;
  static const double spacingXXLarge = 24.0;

  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 20.0;
  static const double iconLarge = 24.0;

  // Control button size
  static const double controlButtonSize = 36.0;
}
