// Re-export split models for backwards compatibility
export 'scale_model.dart';
export 'bank_model.dart';
export 'warehouse_model.dart';
export 'bt_device_model.dart';

import 'scale_model.dart';
import 'bank_model.dart';
import 'bt_device_model.dart';
import 'warehouse_model.dart';

/// Dashboard data wrapper containing all scale-related data.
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
