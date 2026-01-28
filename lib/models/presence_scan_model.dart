enum PresenceScanStatus {
  idle,
  starting,
  scanning,
  stopping,
  error,
}

class PresenceScanState {
  final PresenceScanStatus status;
  final DateTime? lastDetectionAt;
  final int? rssi;
  final String? errorMessage;
  final String? nickname;
  final bool isInPub;

  const PresenceScanState({
    this.status = PresenceScanStatus.idle,
    this.lastDetectionAt,
    this.rssi,
    this.errorMessage,
    this.nickname,
    this.isInPub = false,
  });

  PresenceScanState copyWith({
    PresenceScanStatus? status,
    DateTime? lastDetectionAt,
    int? rssi,
    String? errorMessage,
    String? nickname,
    bool? isInPub,
    bool clearError = false,
    bool clearRssi = false,
    bool clearLastDetection = false,
  }) {
    return PresenceScanState(
      status: status ?? this.status,
      lastDetectionAt:
          clearLastDetection ? null : (lastDetectionAt ?? this.lastDetectionAt),
      rssi: clearRssi ? null : (rssi ?? this.rssi),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      nickname: nickname ?? this.nickname,
      isInPub: isInPub ?? this.isInPub,
    );
  }

  bool get isScanning =>
      status == PresenceScanStatus.scanning ||
      status == PresenceScanStatus.starting;
  bool get hasError => errorMessage != null;
  bool get isActive =>
      status == PresenceScanStatus.scanning ||
      status == PresenceScanStatus.starting;
}
