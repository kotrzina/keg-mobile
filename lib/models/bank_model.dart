import '../utils/formatters.dart';

/// Bank account balance information.
class BankBalance {
  final int accountId;
  final String bankId;
  final String currency;
  final String iban;
  final String bic;
  final double balance;

  BankBalance({
    required this.accountId,
    required this.bankId,
    required this.currency,
    required this.iban,
    required this.bic,
    required this.balance,
  });

  factory BankBalance.fromJson(Map<String, dynamic> json) {
    // Balance comes as string from API
    final balanceStr = json['balance']?.toString() ?? '0';
    final balanceValue = double.tryParse(balanceStr) ?? 0.0;
    // Normalize currency: CZK -> Kč
    final rawCurrency = json['currency'] ?? 'Kč';
    final currency = rawCurrency == 'CZK' ? 'Kč' : rawCurrency;

    return BankBalance(
      accountId: json['account_id'] ?? 0,
      bankId: json['bank_id'] ?? '',
      currency: currency,
      iban: json['iban'] ?? '',
      bic: json['bic'] ?? '',
      balance: balanceValue,
    );
  }
}

/// A single bank transaction.
class BankTransaction {
  final int id;
  final DateTime? date;
  final double amount;
  final String currency;
  final String account;
  final String accountName;
  final String bankName;
  final String bankCode;
  final String variableSymbol;
  final String recipientMessage;
  final String type;

  BankTransaction({
    required this.id,
    this.date,
    required this.amount,
    required this.currency,
    required this.account,
    required this.accountName,
    required this.bankName,
    required this.bankCode,
    required this.variableSymbol,
    required this.recipientMessage,
    required this.type,
  });

  factory BankTransaction.fromJson(Map<String, dynamic> json) {
    // Normalize currency: CZK -> Kč
    final rawCurrency = json['currency'] ?? 'Kč';
    final currency = rawCurrency == 'CZK' ? 'Kč' : rawCurrency;

    // Parse date: extract only the date portion (YYYY-MM-DD) to avoid timezone issues
    // API returns dates in Prague timezone, we only care about the date, not the time
    DateTime? date;
    if (json['date'] != null) {
      final dateStr = json['date'].toString();
      if (dateStr.length >= 10) {
        date = DateTime.tryParse(dateStr.substring(0, 10));
      }
    }

    return BankTransaction(
      id: json['id'] ?? 0,
      date: date,
      amount: Formatters.parseDouble(json['amount']),
      currency: currency,
      account: json['account'] ?? '',
      accountName: json['account_name'] ?? '',
      bankName: json['bank_name'] ?? '',
      bankCode: json['bank_code'] ?? '',
      variableSymbol: json['variable_symbol'] ?? '',
      recipientMessage: json['recipient_message'] ?? '',
      type: json['type'] ?? '',
    );
  }
}
