import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';

class PubStatusCard extends StatelessWidget {
  final PubStatus status;

  const PubStatusCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOpen = status.isOpen;
    final color = isOpen ? const Color(0xFF00C853) : const Color(0xFFFF3B30);
    final bgColor = isOpen ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              bgColor.withValues(alpha:0.15),
              bgColor.withValues(alpha:0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha:0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isOpen ? Icons.local_bar_rounded : Icons.lock_rounded,
                  size: 48,
                  color: color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isOpen ? l10n.open : l10n.closed,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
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
