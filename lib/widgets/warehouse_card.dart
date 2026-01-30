import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class WarehouseCard extends ConsumerStatefulWidget {
  final List<WarehouseItem> warehouse;
  final int totalBeers;

  const WarehouseCard({
    super.key,
    required this.warehouse,
    required this.totalBeers,
  });

  @override
  ConsumerState<WarehouseCard> createState() => _WarehouseCardState();
}

class _WarehouseCardState extends ConsumerState<WarehouseCard> {
  // Track pending changes per keg (positive = increments, negative = decrements)
  final Map<int, int> _pendingDeltas = {};
  // Track pending API calls per keg
  final Map<int, int> _inFlightDeltas = {};
  // Debounce timers per keg
  final Map<int, Timer> _debounceTimers = {};

  @override
  void dispose() {
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  int _getDisplayAmount(WarehouseItem item) {
    final pending = _pendingDeltas[item.keg] ?? 0;
    final inFlight = _inFlightDeltas[item.keg] ?? 0;
    return item.amount + pending + inFlight;
  }

  void _onButtonPressed(int keg, bool increment) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.read(authProvider);

    if (!authState.isValidated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.warehouseAuthRequired)),
      );
      return;
    }

    // Find current item to check bounds
    final item = widget.warehouse.firstWhere((w) => w.keg == keg);
    final currentDisplay = _getDisplayAmount(item);

    // Don't allow going below 0
    if (!increment && currentDisplay <= 0) return;

    setState(() {
      _pendingDeltas[keg] = (_pendingDeltas[keg] ?? 0) + (increment ? 1 : -1);
    });

    // Cancel existing timer for this keg
    _debounceTimers[keg]?.cancel();

    // Start new debounce timer
    _debounceTimers[keg] = Timer(const Duration(milliseconds: 400), () {
      _flushPendingChanges(keg);
    });
  }

  Future<void> _flushPendingChanges(int keg) async {
    final delta = _pendingDeltas[keg];
    if (delta == null || delta == 0) return;

    // Move pending to in-flight
    setState(() {
      _inFlightDeltas[keg] = (_inFlightDeltas[keg] ?? 0) + delta;
      _pendingDeltas.remove(keg);
    });

    final l10n = AppLocalizations.of(context)!;

    try {
      // Send individual API calls for each increment/decrement
      final increment = delta > 0;
      final count = delta.abs();

      for (var i = 0; i < count; i++) {
        await ref
            .read(dashboardProvider.notifier)
            .updateWarehouse(keg: keg, increment: increment);
      }

      // Success - clear in-flight delta (dashboard will refresh with new values)
      if (mounted) {
        setState(() {
          _inFlightDeltas.remove(keg);
        });
      }
    } catch (e) {
      // Revert the in-flight delta on error
      if (mounted) {
        setState(() {
          _inFlightDeltas.remove(keg);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.warehouseUpdateFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isValidated;
    const accentColor = AppColors.primaryLight;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '📦',
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.warehouse,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.beersCount(widget.totalBeers),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: widget.warehouse.map((item) {
                final displayAmount = _getDisplayAmount(item);
                final hasPending = (_pendingDeltas[item.keg] ?? 0) != 0 ||
                    (_inFlightDeltas[item.keg] ?? 0) != 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        if (isAuthenticated) ...[
                          _buildControlButton(
                            icon: Icons.remove,
                            onPressed: displayAmount <= 0
                                ? null
                                : () => _onButtonPressed(item.keg, false),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Row(
                            children: [
                              Text(
                                '${item.keg}L',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              const Spacer(),
                              if (hasPending)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: accentColor,
                                  ),
                                )
                              else
                                Text(
                                  '${item.amount}x',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (isAuthenticated) ...[
                          const SizedBox(width: 12),
                          _buildControlButton(
                            icon: Icons.add,
                            onPressed: () => _onButtonPressed(item.keg, true),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    const accentColor = AppColors.primaryLight;
    final isDisabled = onPressed == null;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDisabled
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : accentColor,
          shape: BoxShape.circle,
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDisabled
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)
              : Colors.white,
        ),
      ),
    );
  }
}
