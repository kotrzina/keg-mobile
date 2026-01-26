import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';

class ScaleInfoCard extends StatelessWidget {
  final ScaleData scale;

  const ScaleInfoCard({super.key, required this.scale});

  String _formatTimeSince(DateTime? lastUpdate, AppLocalizations l10n) {
    if (lastUpdate == null) return l10n.unknown;

    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    if (difference.inDays > 0) {
      return l10n.timeAgo('${difference.inDays}d ${difference.inHours % 24}h');
    } else if (difference.inHours > 0) {
      return l10n.timeAgo('${difference.inHours}h ${difference.inMinutes % 60}m');
    } else if (difference.inMinutes > 0) {
      return l10n.timeAgo('${difference.inMinutes}m');
    } else {
      return l10n.justNow;
    }
  }

  Widget _buildSignalIndicator(double rssi) {
    int bars;
    Color color;

    if (rssi >= -50) {
      bars = 4;
      color = const Color(0xFF00C853);
    } else if (rssi >= -60) {
      bars = 3;
      color = const Color(0xFF00C853);
    } else if (rssi >= -70) {
      bars = 2;
      color = const Color(0xFFFF9500);
    } else {
      bars = 1;
      color = const Color(0xFFFF3B30);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        final isActive = index < bars;
        return Container(
          width: 5,
          height: 8 + (index * 4).toDouble(),
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: isActive ? color : color.withValues(alpha:0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = scale.isOk ? const Color(0xFF00C853) : const Color(0xFFFF3B30);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.scale_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.scaleInfo,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha:0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        scale.isOk ? Icons.check_circle_rounded : Icons.error_rounded,
                        color: statusColor,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        scale.isOk ? l10n.statusOk : l10n.statusError,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              context,
              l10n.weight,
              '${(scale.lastWeight / 1000).toStringAsFixed(2)} kg',
              Icons.fitness_center_rounded,
            ),
            const SizedBox(height: 10),
            _buildInfoRow(
              context,
              l10n.lastPour,
              scale.lastAtDuration.isNotEmpty
                  ? l10n.timeAgo(scale.lastAtDuration)
                  : _formatTimeSince(scale.lastAt, l10n),
              Icons.access_time_rounded,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.signal_cellular_alt_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.signal,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                _buildSignalIndicator(scale.rssi),
                const SizedBox(width: 8),
                Text(
                  '${scale.rssi.toStringAsFixed(0)} dBm',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
