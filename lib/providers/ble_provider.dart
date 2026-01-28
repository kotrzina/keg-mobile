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

  Future<void> scanForDevice() async {
    state = state.copyWith(
      status: BleConnectionStatus.scanning,
      discoveredDevices: [],
      clearError: true,
      clearConnectedDevice: true,
    );

    // On Android, check for existing bonded device first
    if (BleService.isAndroid) {
      final bondedDevice = await _service.findBondedPanBotka();
      if (bondedDevice != null) {
        state = state.copyWith(
          status: BleConnectionStatus.alreadyBonded,
          connectedDevice: bondedDevice,
        );
        return;
      }
    }

    await _service.startScan(
      onResults: (results) {
        state = state.copyWith(discoveredDevices: results);

        // When PanBotka is found, stop scanning and set deviceFound state
        final panBotka = results.where(BleService.isTargetDevice).firstOrNull;
        if (panBotka != null && state.status == BleConnectionStatus.scanning) {
          _service.stopScan();
          state = state.copyWith(
            status: BleConnectionStatus.deviceFound,
            connectedDevice: panBotka.device,
          );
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

  Future<void> startPairing() async {
    final device = state.connectedDevice;
    if (device == null) return;
    await connect(device);
  }

  Future<void> forgetAndRepair() async {
    if (!BleService.isAndroid) return;

    final device = state.connectedDevice;
    if (device == null) return;

    state = state.copyWith(
      status: BleConnectionStatus.scanning,
      clearError: true,
    );

    final removed = await _service.removeBond(device);
    if (removed) {
      // Start fresh pairing
      connect(device);
    } else {
      state = state.copyWith(
        status: BleConnectionStatus.error,
        errorMessage: 'Failed to remove existing pairing.',
      );
    }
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
      onConnected: () async {
        // Connection established - read characteristic to trigger OS pairing dialog
        state = state.copyWith(
          status: BleConnectionStatus.pairing,
          connectedDevice: device,
        );
        // This triggers the OS pairing dialog (characteristic requires encryption)
        await _service.discoverAndReadCharacteristic(device);
      },
      onDisconnected: () {
        // Ignore disconnects while in pairing state - user will dismiss manually
        if (state.status != BleConnectionStatus.pairing) {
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
