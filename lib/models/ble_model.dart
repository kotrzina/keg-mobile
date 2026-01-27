import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum BleConnectionStatus {
  disconnected,
  scanning,
  connecting,
  pairing,
  verifying,
  connected,
  success,
  error,
}

class BleState {
  final BleConnectionStatus status;
  final List<ScanResult> discoveredDevices;
  final BluetoothDevice? connectedDevice;
  final String? errorMessage;

  const BleState({
    this.status = BleConnectionStatus.disconnected,
    this.discoveredDevices = const [],
    this.connectedDevice,
    this.errorMessage,
  });

  BleState copyWith({
    BleConnectionStatus? status,
    List<ScanResult>? discoveredDevices,
    BluetoothDevice? connectedDevice,
    String? errorMessage,
    bool clearConnectedDevice = false,
    bool clearError = false,
  }) {
    return BleState(
      status: status ?? this.status,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connectedDevice:
          clearConnectedDevice ? null : (connectedDevice ?? this.connectedDevice),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  bool get isConnected => status == BleConnectionStatus.connected;
  bool get isScanning => status == BleConnectionStatus.scanning;
}
