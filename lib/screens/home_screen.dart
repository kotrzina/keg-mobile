import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/dashboard_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tick_provider.dart';
import '../widgets/pub_status_card.dart';
import '../widgets/beer_level_card.dart';
import '../widgets/warehouse_card.dart';
import '../widgets/bank_card.dart';
import '../widgets/bt_devices_card.dart';
import '../widgets/calendar_card.dart';
import '../widgets/dialogs/auth_dialog.dart';
import 'calendar_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showAuthDialog(BuildContext context, WidgetRef ref) {
    final currentToken = ref.read(authTokenProvider) ?? '';
    final controller = TextEditingController(text: currentToken);

    showDialog(
      context: context,
      builder: (context) => AuthDialog(controller: controller),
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
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!kIsWeb)
                    IconButton(
                      icon: const Icon(Icons.calendar_month_rounded),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CalendarScreen()),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.chat_rounded),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    ),
                  ),
                ],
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
                      if (!kIsWeb) ...[
                        const CalendarCard(),
                        const SizedBox(height: 12),
                      ],
                      BeerLevelCard(scale: data.scale),
                      const SizedBox(height: 12),
                      BtDevicesCard(
                        devices: data.btDevices,
                        lastOk: data.btDevicesLastOk,
                      ),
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
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Consumer(
                builder: (context, ref, _) {
                  final lastFetch = ref.watch(lastFetchTimeProvider);

                  // Watch tick provider for live updates
                  ref.watch(tickProvider);

                  final secondsAgo = lastFetch != null
                      ? DateTime.now().difference(lastFetch).inSeconds
                      : 0;

                  return Center(
                    child: Text(
                      '${secondsAgo}s',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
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
