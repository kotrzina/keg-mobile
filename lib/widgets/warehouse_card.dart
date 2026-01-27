import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final Set<int> _loadingKegs = {};

  Future<void> _updateWarehouse(int keg, bool increment) async {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.read(authProvider);

    if (!authState.isValidated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.warehouseAuthRequired)),
      );
      return;
    }

    setState(() => _loadingKegs.add(keg));

    try {
      await ref
          .read(dashboardProvider.notifier)
          .updateWarehouse(keg: keg, increment: increment);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.warehouseUpdateFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingKegs.remove(keg));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isValidated;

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
                    Icons.warehouse_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.warehouse,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Text(
                  l10n.beersCount(widget.totalBeers),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: widget.warehouse.map((item) {
                final isLoading = _loadingKegs.contains(item.keg);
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        if (isAuthenticated) ...[
                          _buildControlButton(
                            icon: Icons.remove,
                            onPressed: isLoading || item.amount <= 0
                                ? null
                                : () => _updateWarehouse(item.keg, false),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: isLoading
                              ? const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : Row(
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
                            onPressed:
                                isLoading ? null : () => _updateWarehouse(item.keg, true),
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
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton.filled(
        padding: EdgeInsets.zero,
        iconSize: 18,
        onPressed: onPressed,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          foregroundColor: Theme.of(context).colorScheme.primary,
          disabledBackgroundColor:
              Theme.of(context).colorScheme.surfaceContainerHighest,
          disabledForegroundColor:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
