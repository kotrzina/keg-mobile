/// A Bluetooth device detected by the backend.
class BtDevice {
  final String name;
  final String identityAddress;
  final int rssi;
  final bool known;
  final DateTime? lastSeen;

  BtDevice({
    required this.name,
    required this.identityAddress,
    required this.rssi,
    required this.known,
    this.lastSeen,
  });

  factory BtDevice.fromJson(Map<String, dynamic> json) {
    // Parse last_seen timestamp (format: "2026-01-29 00:15:45" in Europe/Prague)
    DateTime? lastSeen;
    if (json['last_seen'] != null) {
      // Replace space with T to make it ISO 8601 compatible
      final dateStr = json['last_seen'].toString().replaceFirst(' ', 'T');
      lastSeen = DateTime.tryParse(dateStr);
    }

    return BtDevice(
      name: json['name'] ?? '',
      identityAddress: json['identity_address'] ?? '',
      rssi: json['rssi'] ?? 0,
      known: json['known'] ?? false,
      lastSeen: lastSeen,
    );
  }
}
