import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  static const Duration scanTimeout = Duration(seconds: 10);
  static const String targetDeviceName = 'PanBotka';
  static const String serviceUuid = '4fafc201-1fb5-459e-8fcc-c5c9c331914b';
  static const String characteristicUuid = 'beb5483e-36e1-4688-b7f5-ea07361b26a8';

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

  /// Discovers services and attempts to read the characteristic.
  /// Returns the characteristic value if successful (confirms bonding worked),
  /// or null if the characteristic couldn't be read.
  Future<String?> discoverAndReadCharacteristic(BluetoothDevice device) async {
    try {
      final services = await device.discoverServices();

      for (final service in services) {
        if (service.uuid.toString().toLowerCase() == serviceUuid.toLowerCase()) {
          for (final characteristic in service.characteristics) {
            if (characteristic.uuid.toString().toLowerCase() ==
                characteristicUuid.toLowerCase()) {
              // Reading this characteristic requires encryption,
              // so success confirms bonding worked
              final value = await characteristic.read();
              return String.fromCharCodes(value);
            }
          }
        }
      }
      return null;
    } catch (e) {
      // Read failure could mean bonding didn't complete or encryption failed
      return null;
    }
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

  /// Platform check helpers
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isApplePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Finds a bonded PanBotka device (Android only).
  /// Returns the device if found, null otherwise.
  Future<BluetoothDevice?> findBondedPanBotka() async {
    if (!isAndroid) return null;

    try {
      final bondedDevices = await FlutterBluePlus.bondedDevices;
      for (final device in bondedDevices) {
        if (device.platformName.contains(targetDeviceName)) {
          return device;
        }
      }
    } catch (e) {
      // Ignore errors - just return null
    }
    return null;
  }

  /// Verifies if a device is already bonded by attempting to read the encrypted characteristic.
  /// Returns true if already bonded (read succeeds without pairing prompt), false otherwise.
  /// Used on iOS/macOS where we can't query bonded devices directly.
  Future<bool> verifyExistingBond(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 5));

      // Small delay to ensure connection is stable
      await Future.delayed(const Duration(milliseconds: 500));

      final value = await discoverAndReadCharacteristic(device);

      // Disconnect after check
      await device.disconnect();

      // If we successfully read the characteristic without a pairing prompt,
      // the device is already bonded
      return value != null;
    } catch (e) {
      try {
        await device.disconnect();
      } catch (_) {}
      return false;
    }
  }

  /// Removes the bond with a device (Android only).
  /// Returns true if successful, false otherwise.
  Future<bool> removeBond(BluetoothDevice device) async {
    if (!isAndroid) return false;

    try {
      await device.removeBond();
      // Wait a bit for the bond removal to take effect
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      return false;
    }
  }
}
