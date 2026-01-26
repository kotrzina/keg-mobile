import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class BankCard extends ConsumerStatefulWidget {
  final BankBalance balance;
  final List<BankTransaction> transactions;

  const BankCard({
    super.key,
    required this.balance,
    required this.transactions,
  });

  @override
  ConsumerState<BankCard> createState() => _BankCardState();
}

class _BankCardState extends ConsumerState<BankCard> {
  bool _isLoadingQR = false;
  bool _isRefreshing = false;

  List<BankTransaction> get _sortedTransactions {
    final transactions = List<BankTransaction>.from(widget.transactions);
    transactions.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return 1;
      if (b.date == null) return -1;
      return b.date!.compareTo(a.date!); // Newest first
    });
    return transactions;
  }

  void _showAmountDialog() {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.enterAmount),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.amountHint,
              suffixText: 'Kč',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.invalidAmount;
              }
              final amount = int.tryParse(value);
              if (amount == null || amount <= 0) {
                return l10n.invalidAmount;
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final amount = int.parse(controller.text);
                Navigator.of(context).pop();
                _fetchAndShowPaymentQR(amount);
              }
            },
            child: Text(l10n.generate),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchAndShowPaymentQR(int amount) async {
    final l10n = AppLocalizations.of(context)!;
    final authToken = ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) return;

    setState(() => _isLoadingQR = true);
    try {
      final apiService = ref.read(apiServiceProvider);
      final qrBytes = await apiService.fetchPaymentQR(
        authToken: authToken,
        amount: amount,
      );
      if (mounted) {
        _showQRDialog(qrBytes, amount);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToLoadQR)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingQR = false);
      }
    }
  }

  void _showQRDialog(Uint8List qrBytes, int amount) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.paymentQR),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 256,
              height: 256,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  qrBytes,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.amountDisplay(amount),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshBank() async {
    final l10n = AppLocalizations.of(context)!;
    final authToken = ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) return;

    setState(() => _isRefreshing = true);
    try {
      final apiService = ref.read(apiServiceProvider);
      await apiService.refreshBank(authToken: authToken);
      if (mounted) {
        ref.invalidate(dashboardProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToRefreshBank)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isAuthenticated = authState.isValidated;
    final currencyFormat = NumberFormat.currency(
      locale: 'cs_CZ',
      symbol: widget.balance.currency,
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd.MM.yyyy');
    const greenColor = Color(0xFF00C853);
    const redColor = Color(0xFFFF3B30);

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
                    Icons.account_balance_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    l10n.bank,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isAuthenticated) ...[
                  const SizedBox(width: 8),
                  _isLoadingQR
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: const Icon(Icons.qr_code, size: 20),
                          tooltip: l10n.showPaymentQR,
                          onPressed: _showAmountDialog,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                  _isRefreshing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: const Icon(Icons.refresh, size: 20),
                          tooltip: l10n.refreshBank,
                          onPressed: _refreshBank,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                ],
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: greenColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currencyFormat.format(widget.balance.balance),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: greenColor,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.transactions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.recentTransactions,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: Column(
                    children: _sortedTransactions.map((transaction) {
                      final isPositive = transaction.amount >= 0;
                      final color = isPositive ? greenColor : redColor;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isPositive
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 14,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transaction.accountName.isNotEmpty
                                        ? transaction.accountName
                                        : transaction.recipientMessage,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                  if (transaction.date != null)
                                    Text(
                                      dateFormat.format(transaction.date!),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              '${isPositive ? '+' : ''}${currencyFormat.format(transaction.amount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
