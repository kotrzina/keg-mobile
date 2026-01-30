import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bt_device_model.dart';
import '../../providers/dashboard_provider.dart';

/// Dialog for renaming a Bluetooth device.
class RenameDialog extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final BtDevice device;
  final AppLocalizations l10n;

  const RenameDialog({
    super.key,
    required this.controller,
    required this.device,
    required this.l10n,
  });

  @override
  ConsumerState<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends ConsumerState<RenameDialog> {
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 12),
          Text(
            'RSSI: ${widget.device.rssi} dBm',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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
