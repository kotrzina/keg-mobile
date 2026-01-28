import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/presence_scan_provider.dart';
import '../services/presence_scan_service.dart';

/// Format duration with two highest time units (e.g., "2m14s", "1h23m", "3d12h")
String _formatLastSeen(Duration duration) {
  final days = duration.inDays;
  final hours = duration.inHours % 24;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;

  if (days > 0) {
    return '${days}d${hours}h';
  } else if (hours > 0) {
    return '${hours}h${minutes}m';
  } else if (minutes > 0) {
    return '${minutes}m${seconds}s';
  } else {
    return '${seconds}s';
  }
}

class BtDevicesCard extends ConsumerWidget {
  final List<BtDevice> devices;
  final DateTime? lastOk;

  const BtDevicesCard({
    super.key,
    required this.devices,
    this.lastOk,
  });

  String _formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else if (duration.inHours < 24) {
      return '${duration.inHours}h';
    } else {
      return '${duration.inDays}d';
    }
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref, BtDevice device) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: device.name);

    showDialog(
      context: context,
      builder: (context) => _RenameDialog(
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
    final knownDevices = devices.where((d) => d.known).toList();
    final unknownDevices = devices.where((d) => !d.known).toList();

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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.bluetooth_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.btDevices,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                if (lastOk != null) ...[
                  Text(
                    l10n.lastSync(_formatDuration(DateTime.now().difference(lastOk!))),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  '${devices.length}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // User's own presence row (Android only, when in pub)
            if (isUserInPub) ...[
              _UserPresenceRow(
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
                  title: Text(
                    l10n.unknownDevices(unknownDevices.length),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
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
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                device.known ? Icons.check_circle_rounded : Icons.device_unknown_rounded,
                size: 20,
                color: device.known
                    ? Colors.green
                    : Theme.of(context).colorScheme.onSurfaceVariant,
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
                _LiveLastSeen(lastSeen: device.lastSeen!),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserPresenceRow extends ConsumerWidget {
  final String? nickname;
  final int? rssi;
  final AppLocalizations l10n;

  const _UserPresenceRow({
    required this.nickname,
    required this.rssi,
    required this.l10n,
  });

  void _showNicknameDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: nickname ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.presenceSetNickname),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: l10n.presenceNicknameHint,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final newNickname = controller.text.trim();
              if (newNickname.isNotEmpty) {
                ref.read(presenceScanProvider.notifier).setNickname(newNickname);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hasNickname = nickname != null && nickname!.isNotEmpty;

    return GestureDetector(
      onTap: () => _showNicknameDialog(context, ref),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.green.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_on,
              size: 20,
              color: Colors.green,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.presenceInPub,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasNickname ? nickname! : l10n.presenceTapToSetNickname,
                    style: hasNickname
                        ? theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          )
                        : theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                  ),
                ],
              ),
            ),
            if (rssi != null) ...[
              Text(
                '$rssi dBm',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.edit,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _RenameDialog extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final BtDevice device;
  final AppLocalizations l10n;

  const _RenameDialog({
    required this.controller,
    required this.device,
    required this.l10n,
  });

  @override
  ConsumerState<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends ConsumerState<_RenameDialog> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _renameDevice() async {
    final newName = widget.controller.text.trim();
    if (newName.isEmpty) {
      setState(() => _errorMessage = widget.l10n.deviceNameRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(dashboardProvider.notifier).renameDevice(
            identityAddress: widget.device.identityAddress,
            deviceName: newName,
          );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = widget.l10n.deviceRenameFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.l10n.renameDevice),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: widget.controller,
            decoration: InputDecoration(
              hintText: widget.l10n.deviceNameHint,
              border: const OutlineInputBorder(),
              errorText: _errorMessage,
            ),
            enabled: !_isLoading,
            autofocus: true,
            onSubmitted: (_) => _renameDevice(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(widget.l10n.cancel),
        ),
        TextButton(
          onPressed: _isLoading ? null : _renameDevice,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.l10n.save),
        ),
      ],
    );
  }
}

/// A widget that displays the time since lastSeen and updates every second
class _LiveLastSeen extends StatefulWidget {
  final DateTime lastSeen;

  const _LiveLastSeen({required this.lastSeen});

  @override
  State<_LiveLastSeen> createState() => _LiveLastSeenState();
}

class _LiveLastSeenState extends State<_LiveLastSeen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = DateTime.now().difference(widget.lastSeen);
    return Text(
      _formatLastSeen(duration),
      style: TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
