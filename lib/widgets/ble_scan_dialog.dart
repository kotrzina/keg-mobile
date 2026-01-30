import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/ble_model.dart';
import '../providers/ble_provider.dart';
import '../services/ble_service.dart';

class BleScanDialog extends ConsumerStatefulWidget {
  const BleScanDialog({super.key});

  @override
  ConsumerState<BleScanDialog> createState() => _BleScanDialogState();
}

class _BleScanDialogState extends ConsumerState<BleScanDialog> {
  bool _canShowResult = false;

  @override
  void initState() {
    super.initState();
    // Reset state and start scan when dialog opens
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(bleProvider.notifier).reset();
      ref.read(bleProvider.notifier).scanForDevice();
      // Wait minimum time before showing results (prevents immediate error flash)
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _canShowResult = true);
      }
    });
  }

  void _startPairing() {
    HapticFeedback.heavyImpact();
    ref.read(bleProvider.notifier).startPairing();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleProvider);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.infoLight.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.bluetooth,
              size: 24,
              color: AppColors.infoLight,
            ),
          ),
          const SizedBox(width: 12),
          const Text('Pan Botka'),
        ],
      ),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContent(bleState, l10n),
          ],
        ),
      ),
      actions: _buildActions(context, ref, bleState, l10n),
    );
  }

  Widget _buildContent(BleState state, AppLocalizations l10n) {
    // Show loading until minimum scan time has passed
    if (!_canShowResult) {
      return _buildLoadingState(l10n.searchingForDevice);
    }

    switch (state.status) {
      case BleConnectionStatus.disconnected:
      case BleConnectionStatus.scanning:
        return _buildLoadingState(l10n.searchingForDevice);
      case BleConnectionStatus.deviceFound:
        return _buildDeviceFoundState(l10n);
      case BleConnectionStatus.alreadyBonded:
        return _buildAlreadyBondedState(l10n);
      case BleConnectionStatus.connecting:
        return _buildLoadingState(l10n.connecting);
      case BleConnectionStatus.pairing:
        return _buildPairingState(l10n);
      case BleConnectionStatus.error:
        return _buildErrorState(state.errorMessage ?? l10n.errorOccurred);
    }
  }

  Widget _buildDeviceFoundState(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _startPairing,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.successLight.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.successLight.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              '✅',
              style: TextStyle(fontSize: 48),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.tapToStartPairing,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(String message) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 64,
          height: 64,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.infoLight,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildPairingState(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Text(
            '📱',
            style: TextStyle(fontSize: 48),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.acceptPairingRequest,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.pairingDialogInfo,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAlreadyBondedState(AppLocalizations l10n) {
    final infoText = BleService.isApplePlatform
        ? l10n.deviceAlreadyPairedInfoApple
        : l10n.deviceAlreadyPairedInfo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.infoLight.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Text(
            '🔗',
            style: TextStyle(fontSize: 48),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          '',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.infoLight,
          ),
        ),
        Text(
          l10n.deviceAlreadyPaired,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.infoLight,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          infoText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.errorLight.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Text(
            '❌',
            style: TextStyle(fontSize: 48),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.errorLight,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    WidgetRef ref,
    BleState state,
    AppLocalizations l10n,
  ) {
    // Only show cancel during initial scan period
    if (!_canShowResult) {
      final notifier = ref.read(bleProvider.notifier);
      return [
        TextButton(
          onPressed: () {
            notifier.stopScan();
            notifier.reset();
            Navigator.pop(context);
          },
          child: Text(l10n.cancel),
        ),
      ];
    }

    final notifier = ref.read(bleProvider.notifier);

    switch (state.status) {
      case BleConnectionStatus.disconnected:
      case BleConnectionStatus.scanning:
        return [
          TextButton(
            onPressed: () {
              notifier.stopScan();
              notifier.reset();
              Navigator.pop(context);
            },
            child: Text(l10n.cancel),
          ),
        ];
      case BleConnectionStatus.deviceFound:
        return [];
      case BleConnectionStatus.connecting:
        return [
          TextButton(
            onPressed: () {
              notifier.disconnect();
              notifier.reset();
              Navigator.pop(context);
            },
            child: Text(l10n.cancel),
          ),
        ];
      case BleConnectionStatus.pairing:
      case BleConnectionStatus.alreadyBonded:
        return [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              notifier.disconnect();
              notifier.reset();
              Navigator.pop(context);
            },
            child: Text(l10n.done),
          ),
          if (BleService.isAndroid && state.status == BleConnectionStatus.alreadyBonded)
            TextButton(
              onPressed: () => notifier.forgetAndRepair(),
              child: Text(l10n.forgetAndRepair),
            ),
        ];
      case BleConnectionStatus.error:
        return [
          TextButton(
            onPressed: () {
              notifier.reset();
              Navigator.pop(context);
            },
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              notifier.reset();
              notifier.scanForDevice();
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ];
    }
  }
}
