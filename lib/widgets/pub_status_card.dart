import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';

class PubStatusCard extends StatelessWidget {
  final PubStatus status;

  const PubStatusCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOpen = status.isOpen;

    // Use semantic colors for open/closed states
    final color = isOpen
        ? AppColors.successLight  // Green for open
        : AppColors.errorLight;   // Red for closed

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.15),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isOpen ? '🍺' : '😴',
                style: const TextStyle(fontSize: 40),
              ),
              const SizedBox(width: 16),
              Text(
                isOpen ? l10n.open : l10n.closed,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
