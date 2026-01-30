import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Utility class for formatting values.
class Formatters {
  Formatters._();

  /// Parse a dynamic value to double, with fallback to 0.0.
  static double parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0.0;
  }

  /// Format duration with two highest time units (e.g., "2m14s", "1h23m", "3d12h").
  static String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (days > 0) {
      return '${days}d${hours}h';
    } else if (hours > 0) {
      return '${hours}h${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  /// Get color based on last seen duration.
  ///
  /// - Green: < 10 minutes (recent)
  /// - Amber: 10-15 minutes (getting old)
  /// - Red: >= 15 minutes (stale)
  static Color getDurationColor(Duration duration) {
    if (duration.inMinutes >= 15) {
      return AppColors.errorLight; // Red - stale
    } else if (duration.inMinutes >= 10) {
      return AppColors.primaryLight; // Amber - getting old
    } else {
      return AppColors.successLight; // Green - recent
    }
  }
}
