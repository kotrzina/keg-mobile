import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/dashboard_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/ble_provider.dart';
import '../providers/ble_presence_provider.dart';
import '../models/ble_model.dart';
import '../widgets/pub_status_card.dart';
import '../widgets/beer_level_card.dart';
import '../widgets/warehouse_card.dart';
import '../widgets/bank_card.dart';
import '../widgets/bt_devices_card.dart';
import '../widgets/ble_scan_dialog.dart';
import 'chat_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showAuthDialog(BuildContext context, WidgetRef ref) {
    final currentToken = ref.read(authTokenProvider) ?? '';
    final controller = TextEditingController(text: currentToken);

    showDialog(
      context: context,
      builder: (context) => _AuthDialog(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final authState = ref.watch(authProvider);
              if (!authState.isValidated) return const SizedBox.shrink();

              final bleState = ref.watch(bleProvider);
              final presenceState = ref.watch(blePresenceProvider);

              // Only show button when device is nearby or actively pairing
              final isActivePairing =
                  bleState.status != BleConnectionStatus.disconnected &&
                      bleState.status != BleConnectionStatus.error;
              if (!presenceState.isNearby && !isActivePairing) {
                return const SizedBox.shrink();
              }

              final isActive = bleState.status == BleConnectionStatus.connected ||
                  bleState.status == BleConnectionStatus.pairing ||
                  bleState.status == BleConnectionStatus.success;
              final isScanning = bleState.status == BleConnectionStatus.scanning ||
                  bleState.status == BleConnectionStatus.connecting;

              IconData icon;
              Color? color;

              if (isActive) {
                icon = Icons.bluetooth_connected;
                color = Colors.green;
              } else if (isScanning) {
                icon = Icons.bluetooth_searching;
                color = Colors.blue;
              } else if (bleState.status == BleConnectionStatus.error) {
                icon = Icons.bluetooth_disabled;
                color = Colors.red;
              } else {
                icon = Icons.bluetooth;
                color = null;
              }

              return IconButton(
                icon: Icon(icon, color: color),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const BleScanDialog(),
                ),
              );
            },
          ),
          Consumer(
            builder: (context, ref, _) {
              final authState = ref.watch(authProvider);
              if (!authState.isValidated) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.chat_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                ),
              );
            },
          ),
          Consumer(
            builder: (context, ref, _) {
              final authState = ref.watch(authProvider);
              if (authState.isValidated) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.key_rounded),
                onPressed: () => _showAuthDialog(context, ref),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
          ),
        ],
      ),
      body: dashboardAsync.when(
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              PubStatusCard(status: data.pub),
              Consumer(
                builder: (context, ref, _) {
                  final authState = ref.watch(authProvider);
                  if (!authState.isValidated) return const SizedBox.shrink();
                  return Column(
                    children: [
                      const SizedBox(height: 12),
                      BeerLevelCard(scale: data.scale),
                      const SizedBox(height: 12),
                      BankCard(
                        balance: data.bankBalance,
                        transactions: data.bankTransactions,
                      ),
                      const SizedBox(height: 12),
                      WarehouseCard(
                        warehouse: data.warehouse,
                        totalBeers: data.warehouseBeersLeft,
                      ),
                      const SizedBox(height: 12),
                      BtDevicesCard(devices: data.btDevices),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.loadingDashboard),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.failedToLoadData,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () =>
                      ref.read(dashboardProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthDialog extends ConsumerStatefulWidget {
  final TextEditingController controller;

  const _AuthDialog({required this.controller});

  @override
  ConsumerState<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends ConsumerState<_AuthDialog> {
  bool _isValidating = false;
  String? _errorMessage;

  Future<void> _validateAndSave() async {
    final token = widget.controller.text.trim();
    if (token.isEmpty) {
      ref.read(authProvider.notifier).clearToken();
      if (mounted) {
        Navigator.pop(context);
        ref.read(dashboardProvider.notifier).refresh();
      }
      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    final isValid = await ref.read(authProvider.notifier).setAndValidateToken(token);

    if (!mounted) return;

    if (isValid) {
      Navigator.pop(context);
      ref.read(dashboardProvider.notifier).refresh();
    } else {
      setState(() {
        _isValidating = false;
        _errorMessage = 'Invalid password';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.authorizationToken),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: widget.controller,
            decoration: InputDecoration(
              hintText: l10n.enterAuthToken,
              border: const OutlineInputBorder(),
              errorText: _errorMessage != null ? l10n.invalidPassword : null,
            ),
            obscureText: true,
            enabled: !_isValidating,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isValidating ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _isValidating ? null : _validateAndSave,
          child: _isValidating
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
