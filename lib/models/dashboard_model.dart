double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '0') ?? 0.0;
}

class DashboardData {
  final ScaleData scale;

  DashboardData({required this.scale});

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      scale: ScaleData.fromJson(json['scale'] ?? {}),
    );
  }

  // Convenience getters for cleaner access
  PubStatus get pub => scale.pub;
  List<WarehouseItem> get warehouse => scale.warehouse;
  int get warehouseBeersLeft => scale.warehouseBeersLeft;
  BankBalance get bankBalance => scale.bankBalance;
  List<BankTransaction> get bankTransactions => scale.bankTransactions;
  List<BtDevice> get btDevices => scale.btDevices;
  DateTime? get btDevicesLastOk => scale.btDevicesLastOk;
}

class ScaleData {
  final int beersLeft;
  final int beersTotal;
  final double lastWeight;
  final String lastWeightFormatted;
  final bool isOk;
  final bool isLow;
  final DateTime? lastAt;
  final String lastAtDuration;
  final DateTime? lastUpdate;
  final String lastUpdateDuration;
  final double rssi;
  final int activeKeg;
  final DateTime? activeKegAt;
  final PubStatus pub;
  final List<WarehouseItem> warehouse;
  final int warehouseBeersLeft;
  final BankBalance bankBalance;
  final List<BankTransaction> bankTransactions;
  final List<BtDevice> btDevices;
  final DateTime? btDevicesLastOk;

  ScaleData({
    required this.beersLeft,
    required this.beersTotal,
    required this.lastWeight,
    required this.lastWeightFormatted,
    required this.isOk,
    required this.isLow,
    this.lastAt,
    required this.lastAtDuration,
    this.lastUpdate,
    required this.lastUpdateDuration,
    required this.rssi,
    required this.activeKeg,
    this.activeKegAt,
    required this.pub,
    required this.warehouse,
    required this.warehouseBeersLeft,
    required this.bankBalance,
    required this.bankTransactions,
    required this.btDevices,
    this.btDevicesLastOk,
  });

  factory ScaleData.fromJson(Map<String, dynamic> json) {
    return ScaleData(
      beersLeft: json['beers_left'] ?? 0,
      beersTotal: json['beers_total'] ?? 0,
      lastWeight: _parseDouble(json['last_weight']),
      lastWeightFormatted: json['last_weight_formated'] ?? '',
      isOk: json['is_ok'] ?? false,
      isLow: json['is_low'] ?? false,
      lastAt: json['last_at'] != null
          ? DateTime.tryParse(json['last_at'])
          : null,
      lastAtDuration: json['last_at_duration'] ?? '',
      lastUpdate: json['last_update'] != null
          ? DateTime.tryParse(json['last_update'])
          : null,
      lastUpdateDuration: json['last_update_duration'] ?? '',
      rssi: _parseDouble(json['rssi']),
      activeKeg: json['active_keg'] ?? 0,
      activeKegAt: json['active_keg_at'] != null
          ? DateTime.tryParse(json['active_keg_at'])
          : null,
      pub: PubStatus.fromJson(json['pub'] ?? {}),
      warehouse: (json['warehouse'] as List<dynamic>? ?? [])
          .map((e) => WarehouseItem.fromJson(e))
          .toList(),
      warehouseBeersLeft: json['warehouse_beer_left'] ?? 0,
      bankBalance: BankBalance.fromJson(json['bank_balance'] ?? {}),
      bankTransactions: (json['bank_transactions'] as List<dynamic>? ?? [])
          .map((e) => BankTransaction.fromJson(e))
          .toList(),
      btDevices: (json['bt_devices'] as List<dynamic>? ?? [])
          .map((e) => BtDevice.fromJson(e))
          .toList(),
      btDevicesLastOk: json['bt_devices_last_ok'] != null
          ? DateTime.tryParse(json['bt_devices_last_ok'])
          : null,
    );
  }
}

class PubStatus {
  final bool isOpen;
  final DateTime? openedAt;
  final DateTime? closedAt;

  PubStatus({
    required this.isOpen,
    this.openedAt,
    this.closedAt,
  });

  factory PubStatus.fromJson(Map<String, dynamic> json) {
    return PubStatus(
      isOpen: json['is_open'] ?? false,
      openedAt:
          json['opened_at'] != null ? DateTime.tryParse(json['opened_at']) : null,
      closedAt:
          json['closed_at'] != null ? DateTime.tryParse(json['closed_at']) : null,
    );
  }
}

class WarehouseItem {
  final int keg;
  final int amount;

  WarehouseItem({
    required this.keg,
    required this.amount,
  });

  factory WarehouseItem.fromJson(Map<String, dynamic> json) {
    return WarehouseItem(
      keg: json['keg'] ?? 0,
      amount: json['amount'] ?? 0,
    );
  }

  // Calculate approximate beers (0.5L per beer)
  int get beers => (keg * amount * 2);
}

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
      amount: _parseDouble(json['amount']),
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

class BtDevice {
  final String name;
  final String identityAddress;
  final int rssi;
  final bool known;
  final DateTime? lastSeen;

  BtDevice({
    required this.name,
    required this.identityAddress,
    required this.rssi,
    required this.known,
    this.lastSeen,
  });

  factory BtDevice.fromJson(Map<String, dynamic> json) {
    // Parse last_seen timestamp (format: "2026-01-29 00:15:45" in Europe/Prague)
    DateTime? lastSeen;
    if (json['last_seen'] != null) {
      // Replace space with T to make it ISO 8601 compatible
      final dateStr = json['last_seen'].toString().replaceFirst(' ', 'T');
      lastSeen = DateTime.tryParse(dateStr);
    }

    return BtDevice(
      name: json['name'] ?? '',
      identityAddress: json['identity_address'] ?? '',
      rssi: json['rssi'] ?? 0,
      known: json['known'] ?? false,
      lastSeen: lastSeen,
    );
  }
}
