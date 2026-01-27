enum PresenceStatus { unknown, detected, notDetected, scanning }

class BlePresenceState {
  final PresenceStatus status;
  final DateTime? lastDetectedAt;
  final int? rssi;

  const BlePresenceState({
    this.status = PresenceStatus.unknown,
    this.lastDetectedAt,
    this.rssi,
  });

  BlePresenceState copyWith({
    PresenceStatus? status,
    DateTime? lastDetectedAt,
    int? rssi,
    bool clearLastDetected = false,
    bool clearRssi = false,
  }) {
    return BlePresenceState(
      status: status ?? this.status,
      lastDetectedAt:
          clearLastDetected ? null : (lastDetectedAt ?? this.lastDetectedAt),
      rssi: clearRssi ? null : (rssi ?? this.rssi),
    );
  }

  bool get isNearby => status == PresenceStatus.detected;
}
