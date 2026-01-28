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
    const accentColor = Color(0xFFF59E0B);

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
                      borderRadius: BorderRadius.circular(16),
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
    const accentColor = Color(0xFFF59E0B);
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
