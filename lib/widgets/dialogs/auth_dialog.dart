import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';

/// Dialog for entering and validating the authorization token.
class AuthDialog extends ConsumerStatefulWidget {
  final TextEditingController controller;

  const AuthDialog({super.key, required this.controller});

  @override
  ConsumerState<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends ConsumerState<AuthDialog> {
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
