import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tick_provider.dart';
import '../../utils/formatters.dart';

/// A widget that displays the time since lastSeen and updates every second.
class LiveLastSeen extends ConsumerWidget {
  final DateTime lastSeen;

  const LiveLastSeen({super.key, required this.lastSeen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the tick provider to rebuild every second, synchronized
    ref.watch(tickProvider);

    final duration = DateTime.now().difference(lastSeen);
    final color = Formatters.getDurationColor(duration);

    return Text(
      Formatters.formatDuration(duration),
      style: TextStyle(
        fontWeight: FontWeight.w500,
        fontSize: 12,
        color: color,
      ),
    );
  }
}
