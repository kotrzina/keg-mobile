import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/presence_scan_provider.dart';

/// Row displaying the user's own presence when in the pub.
class UserPresenceRow extends ConsumerWidget {
  final String? nickname;
  final int? rssi;
  final AppLocalizations l10n;

  const UserPresenceRow({
    super.key,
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
    const greenColor = AppColors.successLight;

    return GestureDetector(
      onTap: () => _showNicknameDialog(context, ref),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: greenColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: greenColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: greenColor.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text(
              '👋',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.presenceInPub,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: greenColor,
                      fontWeight: FontWeight.w600,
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
