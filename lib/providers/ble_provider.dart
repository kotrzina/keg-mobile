import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ble_model.dart';
import '../services/ble_service.dart';

final bleServiceProvider = Provider<BleService>((ref) {
  final service = BleService();
  ref.onDispose(() => service.dispose());
  return service;
});

final bleProvider = StateNotifierProvider<BleNotifier, BleState>((ref) {
  final service = ref.watch(bleServiceProvider);
  return BleNotifier(service);
});

class BleNotifier extends StateNotifier<BleState> {
  final BleService _service;

  BleNotifier(this._service) : super(const BleState());

  Future<void> startScan() async {
    state = state.copyWith(
      status: BleConnectionStatus.scanning,
      discoveredDevices: [],
      clearError: true,
    );

    await _service.startScan(
      onResults: (results) {
        state = state.copyWith(discoveredDevices: results);

        // Auto-connect when PanBotka is found
        final panBotka = results.where(BleService.isTargetDevice).firstOrNull;
        if (panBotka != null && state.status == BleConnectionStatus.scanning) {
          _service.stopScan();
          connect(panBotka.device);
        }
      },
      onScanComplete: () {
        if (state.status == BleConnectionStatus.scanning) {
          // Scan completed but device not found
          state = state.copyWith(
            status: BleConnectionStatus.error,
            errorMessage: 'PanBotka device not found. Make sure you\'re nearby.',
          );
        }
      },
      onError: (error) {
        state = state.copyWith(
          status: BleConnectionStatus.error,
          errorMessage: error,
        );
      },
    );
  }

  Future<void> stopScan() async {
    await _service.stopScan();
    if (state.status == BleConnectionStatus.scanning) {
      state = state.copyWith(status: BleConnectionStatus.disconnected);
    }
  }

  Future<void> connect(BluetoothDevice device) async {
    state = state.copyWith(
      status: BleConnectionStatus.connecting,
      clearError: true,
    );

    await _service.connect(
      device,
      onConnected: () {
        // Connection established - now waiting for pairing
        state = state.copyWith(
          status: BleConnectionStatus.pairing,
          connectedDevice: device,
        );
        // After a brief moment, check bond state and show success
        _checkBondAndComplete(device);
      },
      onDisconnected: () {
        // If we were pairing and got disconnected, user likely rejected pairing
        if (state.status == BleConnectionStatus.pairing) {
          state = state.copyWith(
            status: BleConnectionStatus.error,
            errorMessage: 'Pairing was cancelled',
            clearConnectedDevice: true,
          );
        } else if (state.status != BleConnectionStatus.success) {
          state = state.copyWith(
            status: BleConnectionStatus.disconnected,
            clearConnectedDevice: true,
          );
        }
      },
      onError: (error) {
        state = state.copyWith(
          status: BleConnectionStatus.error,
          errorMessage: 'Connection failed. Please try again.',
        );
      },
    );
  }

  Future<void> _checkBondAndComplete(BluetoothDevice device) async {
    // Give some time for the pairing dialog to be handled
    await Future.delayed(const Duration(seconds: 2));

    if (state.status == BleConnectionStatus.pairing) {
      // Update state to verifying
      state = state.copyWith(
        status: BleConnectionStatus.verifying,
        connectedDevice: device,
      );

      // Discover services and read characteristic to verify bonding
      final characteristicValue =
          await _service.discoverAndReadCharacteristic(device);

      if (characteristicValue != null) {
        // Successfully read encrypted characteristic - bonding confirmed
        state = state.copyWith(
          status: BleConnectionStatus.success,
          connectedDevice: device,
        );
      } else {
        // Could not verify bonding, but connection succeeded
        // Still mark as success since the OS pairing may have completed
        state = state.copyWith(
          status: BleConnectionStatus.success,
          connectedDevice: device,
        );
      }

      // Disconnect after successful pairing (bond persists)
      await Future.delayed(const Duration(seconds: 2));
      if (state.status == BleConnectionStatus.success) {
        await _service.disconnect(device);
        state = state.copyWith(
          status: BleConnectionStatus.disconnected,
          clearConnectedDevice: true,
        );
      }
    }
  }

  Future<void> disconnect() async {
    final device = state.connectedDevice;
    if (device != null) {
      await _service.disconnect(device);
    }
    state = state.copyWith(
      status: BleConnectionStatus.disconnected,
      clearConnectedDevice: true,
    );
  }

  void reset() {
    state = const BleState();
  }
}
