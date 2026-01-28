import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ble_model.dart';
import '../models/presence_scan_model.dart';
import '../services/ble_service.dart';
import '../services/presence_scan_service.dart';
import '../services/persistent_presence_service.dart';
import 'auth_provider.dart';
import 'ble_provider.dart';

const String _presenceNicknameKey = 'presence_nickname';
const String _presenceScanEnabledKey = 'presence_scan_enabled';

final presenceScanProvider =
    StateNotifierProvider<PresenceScanNotifier, PresenceScanState>((ref) {
  return PresenceScanNotifier(ref);
});

class PresenceScanNotifier extends StateNotifier<PresenceScanState>
    with WidgetsBindingObserver {
  final Ref _ref;
  final BleService _bleService = BleService();
  Timer? _presenceTimeoutTimer;
  Timer? _advertisingCheckTimer;
  bool _isAdvertising = false;
  bool _initialized = false;

  // Consider "not in pub" if no detection for 2 minutes
  static const Duration _presenceTimeout = Duration(minutes: 2);

  PresenceScanNotifier(this._ref) : super(const PresenceScanState()) {
    _init();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopAdvertising();
    _presenceTimeoutTimer?.cancel();
    _advertisingCheckTimer?.cancel();
    _bleService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    // Foreground service handles background - nothing specific needed here
  }

  Future<void> _init() async {
    if (!PresenceScanService.isAndroid || _initialized) return;
    _initialized = true;

    // Load saved nickname
    final prefs = await SharedPreferences.getInstance();
    final nickname = prefs.getString(_presenceNicknameKey);

    if (!mounted) return;
    state = state.copyWith(nickname: nickname);

    // Check if service is already running
    final isRunning = await PresenceScanForegroundService.isRunningService();
    if (isRunning) {
      state = state.copyWith(status: PresenceScanStatus.scanning);
      await _startAdvertising();
    }

    // Listen to auth state changes - auto-start/stop based on auth
    _ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.isValidated && !next.isLoading && !state.isActive) {
        // User authenticated - start advertising
        startScanning();
      } else if (!next.isValidated && state.isActive) {
        // User logged out - stop advertising
        stopScanning();
      }
    });

    // Auto-start if already authenticated
    final authState = _ref.read(authProvider);
    if (authState.isValidated && !authState.isLoading) {
      await startScanning();
    }

    // Listen to BLE pairing state - pause during active pairing
    _ref.listen<BleState>(bleProvider, (previous, next) {
      final isPairing = next.status == BleConnectionStatus.scanning ||
          next.status == BleConnectionStatus.connecting ||
          next.status == BleConnectionStatus.pairing;

      final wasPairing = previous != null &&
          (previous.status == BleConnectionStatus.scanning ||
              previous.status == BleConnectionStatus.connecting ||
              previous.status == BleConnectionStatus.pairing);

      if (isPairing && !wasPairing && _isAdvertising) {
        // Pause advertising during pairing
        _pauseAdvertising();
      } else if (!isPairing && wasPairing && state.isActive) {
        // Resume advertising after pairing
        _resumeAdvertising();
      }
    });
  }

  Future<bool> _requestPermissions() async {
    if (!PresenceScanService.isAndroid) return false;

    final bluetoothScan = await Permission.bluetoothScan.request();
    final bluetoothConnect = await Permission.bluetoothConnect.request();
    final bluetoothAdvertise = await Permission.bluetoothAdvertise.request();
    final notification = await Permission.notification.request();

    return bluetoothScan.isGranted &&
        bluetoothConnect.isGranted &&
        bluetoothAdvertise.isGranted &&
        notification.isGranted;
  }

  Future<void> startScanning() async {
    if (!PresenceScanService.isAndroid) return;
    if (state.isActive) return; // Already active

    final authToken = _ref.read(authTokenProvider);
    if (authToken == null) return; // Not authenticated

    state = state.copyWith(status: PresenceScanStatus.starting, clearError: true);

    try {
      // Request permissions
      final hasPermissions = await _requestPermissions();
      if (!hasPermissions) {
        state = state.copyWith(
          status: PresenceScanStatus.idle,
          errorMessage: 'Required permissions not granted',
        );
        return;
      }

      // Check if Bluetooth is ready
      final error = await _bleService.checkBluetoothReady();
      if (error != null) {
        state = state.copyWith(
          status: PresenceScanStatus.idle,
          errorMessage: error,
        );
        return;
      }

      // Start foreground service to keep app alive
      final serviceStarted =
          await PresenceScanForegroundService.startForegroundService();
      if (!serviceStarted) {
        state = state.copyWith(
          status: PresenceScanStatus.idle,
          errorMessage: 'Failed to start foreground service',
        );
        return;
      }

      // Save enabled flag for native code and start WorkManager
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_presenceScanEnabledKey, true);
      await PersistentPresenceService.startPersistentScanning();

      state = state.copyWith(status: PresenceScanStatus.scanning);

      // Start BLE advertising
      await _startAdvertising();
    } catch (e) {
      state = state.copyWith(
        status: PresenceScanStatus.idle,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> stopScanning() async {
    if (!PresenceScanService.isAndroid) return;

    state = state.copyWith(status: PresenceScanStatus.stopping, clearError: true);

    try {
      await _stopAdvertising();
      _presenceTimeoutTimer?.cancel();
      _advertisingCheckTimer?.cancel();
      await PresenceScanForegroundService.stopForegroundService();

      // Clear enabled flag and stop WorkManager
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_presenceScanEnabledKey, false);
      await PersistentPresenceService.stopPersistentScanning();

      state = state.copyWith(status: PresenceScanStatus.idle, isInPub: false);
    } catch (e) {
      state = state.copyWith(
        status: PresenceScanStatus.idle,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> _startAdvertising() async {
    if (_isAdvertising) return;

    try {
      debugPrint('Starting native BLE advertising...');

      final success = await PersistentPresenceService.startNativeAdvertising();
      debugPrint('Native advertising start result: $success');

      _isAdvertising = success;

      if (_isAdvertising) {
        // Periodic check to ensure advertising is still running
        _advertisingCheckTimer?.cancel();
        _advertisingCheckTimer = Timer.periodic(
          const Duration(seconds: 30),
          (_) => _checkAndRestartAdvertising(),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Failed to start BLE advertising: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  Future<void> _stopAdvertising() async {
    if (!_isAdvertising) return;

    try {
      await PersistentPresenceService.stopNativeAdvertising();
      debugPrint('Native BLE advertising stopped');
      _isAdvertising = false;
      _advertisingCheckTimer?.cancel();
    } catch (e) {
      debugPrint('Failed to stop BLE advertising: $e');
    }
  }

  Future<void> _pauseAdvertising() async {
    await _stopAdvertising();
  }

  Future<void> _resumeAdvertising() async {
    if (state.isActive) {
      await _startAdvertising();
    }
  }

  Future<void> _checkAndRestartAdvertising() async {
    if (!_isAdvertising) return;

    try {
      final isAdvertising = await PersistentPresenceService.isNativeAdvertising();
      debugPrint('Periodic advertising check: isAdvertising=$isAdvertising');
      if (!isAdvertising) {
        debugPrint('Advertising stopped unexpectedly, restarting...');
        _isAdvertising = false;
        await _startAdvertising();
      }
    } catch (e) {
      debugPrint('Error checking advertising state: $e');
    }
  }

  void _resetPresenceTimeout() {
    _presenceTimeoutTimer?.cancel();
    _presenceTimeoutTimer = Timer(_presenceTimeout, () {
      if (mounted) {
        state = state.copyWith(isInPub: false);
      }
    });
  }

  // Called when PanBotka detects our device and backend notifies us
  // (This would be via dashboard refresh showing our device in the list)
  void updatePresenceFromBackend(bool isInPub, int? rssi) {
    if (!mounted) return;

    if (isInPub) {
      state = state.copyWith(
        lastDetectionAt: DateTime.now(),
        rssi: rssi,
        isInPub: true,
      );
      _resetPresenceTimeout();
    }
  }

  Future<void> setNickname(String nickname) async {
    // Can only change nickname when in the pub
    if (!state.isInPub) return;

    final trimmed = nickname.trim();
    if (trimmed.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presenceNicknameKey, trimmed);
    state = state.copyWith(nickname: trimmed);
  }
}
