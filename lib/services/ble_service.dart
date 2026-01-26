import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  static const Duration scanTimeout = Duration(seconds: 10);
  static const String targetDeviceName = 'PanBotka';
  static const String serviceUuid = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;

  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;
  Stream<bool> get isScanning => FlutterBluePlus.isScanning;

  Future<bool> isBluetoothOn() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }

  Future<String?> checkBluetoothReady() async {
    // Check if Bluetooth is supported
    if (await FlutterBluePlus.isSupported == false) {
      return 'Bluetooth is not supported on this device';
    }

    // Check adapter state
    final state = await FlutterBluePlus.adapterState.first;

    switch (state) {
      case BluetoothAdapterState.on:
        return null; // Ready
      case BluetoothAdapterState.off:
        return 'Please enable Bluetooth';
      case BluetoothAdapterState.unauthorized:
        return 'Bluetooth permission denied. Please grant permission in Settings.';
      case BluetoothAdapterState.turningOn:
        return 'Bluetooth is turning on, please wait';
      case BluetoothAdapterState.turningOff:
        return 'Bluetooth is turning off';
      default:
        return 'Bluetooth is not available';
    }
  }

  Future<void> startScan({
    required void Function(List<ScanResult>) onResults,
    required void Function() onScanComplete,
    required void Function(String) onError,
  }) async {
    try {
      // Check Bluetooth is ready (handles permissions and state)
      final error = await checkBluetoothReady();
      if (error != null) {
        onError(error);
        return;
      }

      await stopScan();

      _scanSubscription = FlutterBluePlus.scanResults.listen(onResults);

      await FlutterBluePlus.startScan(timeout: scanTimeout);

      // Scan completed
      onScanComplete();
    } catch (e) {
      // Handle permission-related exceptions
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('permission') || errorStr.contains('unauthorized')) {
        onError('Bluetooth permission denied. Please grant permission in Settings.');
      } else {
        onError('Scan failed: $e');
      }
    }
  }

  Future<void> stopScan() async {
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    if (await FlutterBluePlus.isScanning.first) {
      await FlutterBluePlus.stopScan();
    }
  }

  Future<void> connect(
    BluetoothDevice device, {
    required void Function() onConnected,
    required void Function() onDisconnected,
    required void Function(String) onError,
  }) async {
    try {
      await _connectionSubscription?.cancel();

      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.connected) {
          onConnected();
        } else if (state == BluetoothConnectionState.disconnected) {
          onDisconnected();
        }
      });

      await device.connect(timeout: const Duration(seconds: 15));
    } catch (e) {
      onError('Connection failed: $e');
    }
  }

  Future<void> disconnect(BluetoothDevice device) async {
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    await device.disconnect();
  }

  void dispose() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
  }

  static bool isTargetDevice(ScanResult result) {
    final name = result.device.platformName;
    final hasTargetName = name.isNotEmpty && name.contains(targetDeviceName);

    // Check if advertised services contain our target service UUID
    final hasTargetService = result.advertisementData.serviceUuids.any(
      (uuid) => uuid.toString().toLowerCase() == serviceUuid.toLowerCase(),
    );

    return hasTargetName || hasTargetService;
  }
}
