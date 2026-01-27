import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ble_model.dart';
import '../models/ble_presence_model.dart';
import '../services/ble_service.dart';
import 'auth_provider.dart';
import 'app_lifecycle_provider.dart';
import 'ble_provider.dart';

final blePresenceProvider =
    StateNotifierProvider<BlePresenceNotifier, BlePresenceState>((ref) {
  final service = ref.watch(bleServiceProvider);
  return BlePresenceNotifier(ref, service);
});

class BlePresenceNotifier extends StateNotifier<BlePresenceState> {
  final Ref _ref;
  final BleService _service;
  Timer? _scanTimer;
  bool _isScanning = false;

  static const Duration _scanDuration = Duration(seconds: 3);
  static const Duration _scanInterval = Duration(seconds: 30);

  BlePresenceNotifier(this._ref, this._service)
      : super(const BlePresenceState()) {
    _init();
  }

  void _init() {
    // Listen to auth state changes
    _ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.isValidated && !(_ref.read(authProvider).isLoading)) {
        _startPeriodicScanning();
      } else if (!next.isValidated) {
        _stopPeriodicScanning();
      }
    });

    // Listen to app lifecycle changes
    _ref.listen<AppLifecycleState>(appLifecycleProvider, (previous, next) {
      final authState = _ref.read(authProvider);
      if (next == AppLifecycleState.resumed && authState.isValidated) {
        _startPeriodicScanning();
      } else if (next != AppLifecycleState.resumed) {
        _stopPeriodicScanning();
      }
    });

    // Listen to BLE pairing state - pause during active pairing
    _ref.listen<BleState>(bleProvider, (previous, next) {
      final isPairing = next.status == BleConnectionStatus.scanning ||
          next.status == BleConnectionStatus.connecting ||
          next.status == BleConnectionStatus.pairing ||
          next.status == BleConnectionStatus.verifying ||
          next.status == BleConnectionStatus.connected;

      final wasPairing = previous != null &&
          (previous.status == BleConnectionStatus.scanning ||
              previous.status == BleConnectionStatus.connecting ||
              previous.status == BleConnectionStatus.pairing ||
              previous.status == BleConnectionStatus.verifying ||
              previous.status == BleConnectionStatus.connected);

      if (isPairing && !wasPairing) {
        _stopPeriodicScanning();
      } else if (!isPairing && wasPairing) {
        final authState = _ref.read(authProvider);
        final lifecycleState = _ref.read(appLifecycleProvider);
        if (authState.isValidated &&
            lifecycleState == AppLifecycleState.resumed) {
          _startPeriodicScanning();
        }
      }
    });

    // Initial check - start scanning if already authenticated
    final authState = _ref.read(authProvider);
    if (authState.isValidated && !authState.isLoading) {
      _startPeriodicScanning();
    }
  }

  void _startPeriodicScanning() {
    _scanTimer?.cancel();
    // Perform initial scan immediately
    _performPresenceScan();
    // Then schedule periodic scans
    _scanTimer = Timer.periodic(_scanInterval, (_) => _performPresenceScan());
  }

  void _stopPeriodicScanning() {
    _scanTimer?.cancel();
    _scanTimer = null;
    if (_isScanning) {
      _service.stopScan();
      _isScanning = false;
    }
  }

  Future<void> _performPresenceScan() async {
    // Don't scan if BLE pairing is active
    final bleState = _ref.read(bleProvider);
    if (bleState.status != BleConnectionStatus.disconnected &&
        bleState.status != BleConnectionStatus.error &&
        bleState.status != BleConnectionStatus.success) {
      return;
    }

    // Check if Bluetooth is ready
    final error = await _service.checkBluetoothReady();
    if (error != null) {
      return;
    }

    _isScanning = true;
    state = state.copyWith(status: PresenceStatus.scanning);

    bool deviceFound = false;
    int? deviceRssi;

    // Create a completer for scan timeout
    final completer = Completer<void>();

    // Start scan with short timeout
    await _service.startScan(
      onResults: (results) {
        // Check if target device is in results
        for (final result in results) {
          if (BleService.isTargetDevice(result)) {
            deviceFound = true;
            deviceRssi = result.rssi;
            break;
          }
        }
      },
      onScanComplete: () {
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    // Wait for scan duration then stop
    await Future.delayed(_scanDuration);
    await _service.stopScan();
    _isScanning = false;

    if (!mounted) return;

    if (deviceFound) {
      state = BlePresenceState(
        status: PresenceStatus.detected,
        lastDetectedAt: DateTime.now(),
        rssi: deviceRssi,
      );
    } else {
      state = state.copyWith(
        status: PresenceStatus.notDetected,
        clearRssi: true,
      );
    }
  }

  @override
  void dispose() {
    _stopPeriodicScanning();
    super.dispose();
  }
}
