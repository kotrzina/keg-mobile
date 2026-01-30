import '../utils/formatters.dart';
import 'bank_model.dart';
import 'bt_device_model.dart';
import 'warehouse_model.dart';

/// Status of the pub (open/closed).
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

/// Scale data from the backend API.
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
      lastWeight: Formatters.parseDouble(json['last_weight']),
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
      rssi: Formatters.parseDouble(json['rssi']),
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
