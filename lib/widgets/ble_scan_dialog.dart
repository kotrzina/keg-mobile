import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../models/ble_model.dart';
import '../providers/ble_provider.dart';

class BleScanDialog extends ConsumerWidget {
  const BleScanDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleProvider);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.bluetooth, size: 28),
          const SizedBox(width: 12),
          Text(l10n.panBotkaPairing),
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
    switch (state.status) {
      case BleConnectionStatus.disconnected:
        return _buildIdleState(l10n);
      case BleConnectionStatus.scanning:
        return _buildLoadingState(l10n.searchingForDevice);
      case BleConnectionStatus.connecting:
        return _buildLoadingState(l10n.connecting);
      case BleConnectionStatus.pairing:
        return _buildPairingState(l10n);
      case BleConnectionStatus.verifying:
        return _buildLoadingState(l10n.verifyingBond);
      case BleConnectionStatus.connected:
        return _buildLoadingState(l10n.connected);
      case BleConnectionStatus.success:
        return _buildSuccessState(l10n);
      case BleConnectionStatus.error:
        return _buildErrorState(state.errorMessage ?? l10n.errorOccurred);
    }
  }

  Widget _buildIdleState(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.bluetooth,
            size: 48,
            color: Colors.blue.shade700,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.pairDeviceInstructions,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.needToBeInPub,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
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
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: 20),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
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
            color: Colors.orange.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.phonelink_ring,
            size: 48,
            color: Colors.orange.shade700,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.acceptPairingRequest,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.pairingDialogInfo,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessState(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_circle,
            size: 48,
            color: Colors.green.shade700,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.pairingSuccessful,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.devicePaired,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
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
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red.shade700,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.red,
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
    final notifier = ref.read(bleProvider.notifier);

    switch (state.status) {
      case BleConnectionStatus.disconnected:
        return [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            onPressed: () => notifier.startScan(),
            icon: const Icon(Icons.bluetooth_searching),
            label: Text(l10n.pairDevice),
          ),
        ];
      case BleConnectionStatus.scanning:
        return [
          TextButton(
            onPressed: () {
              notifier.stopScan();
              Navigator.pop(context);
            },
            child: Text(l10n.cancel),
          ),
        ];
      case BleConnectionStatus.connecting:
      case BleConnectionStatus.pairing:
      case BleConnectionStatus.verifying:
      case BleConnectionStatus.connected:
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
      case BleConnectionStatus.success:
        return [
          ElevatedButton(
            onPressed: () {
              notifier.reset();
              Navigator.pop(context);
            },
            child: Text(l10n.done),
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
            onPressed: () {
              notifier.reset();
              notifier.startScan();
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ];
    }
  }
}
