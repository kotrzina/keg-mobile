import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../models/bt_device_model.dart';
import '../providers/auth_provider.dart';
import '../providers/presence_scan_provider.dart';
import '../services/presence_scan_service.dart';
import 'bt_devices/live_last_seen.dart';
import 'bt_devices/rename_dialog.dart';
import 'bt_devices/user_presence_row.dart';

class BtDevicesCard extends ConsumerWidget {
  final List<BtDevice> devices;
  final DateTime? lastOk;

  const BtDevicesCard({
    super.key,
    required this.devices,
    this.lastOk,
  });

  void _showRenameDialog(BuildContext context, WidgetRef ref, BtDevice device) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: device.name);

    showDialog(
      context: context,
      builder: (context) => RenameDialog(
        controller: controller,
        device: device,
        l10n: l10n,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isValidated;
    final knownDevices = devices.where((d) => d.known).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final unknownDevices = devices.where((d) => !d.known).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    // Check if user is in the pub (Android only)
    final presenceState = PresenceScanService.isAndroid
        ? ref.watch(presenceScanProvider)
        : null;
    final isUserInPub = presenceState?.isInPub ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '👥',
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.btDevices,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${devices.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.infoLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // User's own presence row (Android only, when in pub)
            if (isUserInPub) ...[
              UserPresenceRow(
                nickname: presenceState!.nickname,
                rssi: presenceState.rssi,
                l10n: l10n,
              ),
              if (knownDevices.isNotEmpty || unknownDevices.isNotEmpty)
                const SizedBox(height: 10),
            ],
            if (knownDevices.isNotEmpty) ...[
              ...knownDevices.map((device) => _buildDeviceRow(
                    context,
                    ref,
                    device,
                    isAuthenticated,
                  )),
            ],
            if (unknownDevices.isNotEmpty) ...[
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  title: Row(
                    children: [
                      const Text(
                        '❓',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.unknownDevices(unknownDevices.length),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  children: unknownDevices
                      .map((device) => _buildDeviceRow(
                            context,
                            ref,
                            device,
                            isAuthenticated,
                          ))
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceRow(
    BuildContext context,
    WidgetRef ref,
    BtDevice device,
    bool isAuthenticated,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: isAuthenticated ? () => _showRenameDialog(context, ref, device) : null,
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
              Text(
                device.known ? '✅' : '❓',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  device.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (device.lastSeen != null)
                LiveLastSeen(lastSeen: device.lastSeen!),
            ],
          ),
        ),
      ),
    );
  }
}
