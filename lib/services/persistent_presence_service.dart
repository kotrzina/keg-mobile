import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Flutter MethodChannel bridge to native Android WorkManager
/// for persistent BLE presence scanning that survives app death.
class PersistentPresenceService {
  static const _channel = MethodChannel('cz.kotrzina.keg_scale_mobile/presence');

  /// Start persistent background scanning using WorkManager.
  /// This runs every 15 minutes when the app is killed.
  static Future<bool> startPersistentScanning() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      final result = await _channel.invokeMethod<bool>('startPersistentScanning');
      return result ?? false;
    } on PlatformException catch (e) {
      // Log error but don't crash
      debugPrint('Failed to start persistent scanning: ${e.message}');
      return false;
    }
  }

  /// Stop persistent background scanning.
  static Future<bool> stopPersistentScanning() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      final result = await _channel.invokeMethod<bool>('stopPersistentScanning');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to stop persistent scanning: ${e.message}');
      return false;
    }
  }

  /// Check if the app is ignoring battery optimizations.
  /// Returns true if exempted, false otherwise.
  static Future<bool> isIgnoringBatteryOptimizations() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;

    try {
      final result = await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check battery optimization status: ${e.message}');
      return false;
    }
  }

  /// Request battery optimization exemption.
  /// Opens the system settings dialog for the user to allow.
  static Future<void> requestBatteryOptimizationExemption() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await _channel.invokeMethod<bool>('requestBatteryOptimizationExemption');
    } on PlatformException catch (e) {
      debugPrint('Failed to request battery optimization exemption: ${e.message}');
    }
  }

  /// Start native BLE advertising (bypasses flutter_ble_peripheral).
  /// Uses Android's BluetoothLeAdvertiser directly for reliability.
  static Future<bool> startNativeAdvertising() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      final result = await _channel.invokeMethod<bool>('startNativeAdvertising');
      debugPrint('Native advertising start result: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to start native advertising: ${e.message}');
      return false;
    }
  }

  /// Stop native BLE advertising.
  static Future<bool> stopNativeAdvertising() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      final result = await _channel.invokeMethod<bool>('stopNativeAdvertising');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to stop native advertising: ${e.message}');
      return false;
    }
  }

  /// Check if native advertising is currently active.
  static Future<bool> isNativeAdvertising() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      final result = await _channel.invokeMethod<bool>('isNativeAdvertising');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check native advertising status: ${e.message}');
      return false;
    }
  }
}
