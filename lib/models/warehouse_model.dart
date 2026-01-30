/// A warehouse item representing kegs of a specific size.
class WarehouseItem {
  final int keg;
  final int amount;

  WarehouseItem({
    required this.keg,
    required this.amount,
  });

  factory WarehouseItem.fromJson(Map<String, dynamic> json) {
    return WarehouseItem(
      keg: json['keg'] ?? 0,
      amount: json['amount'] ?? 0,
    );
  }

  /// Calculate approximate beers (0.5L per beer).
  int get beers => (keg * amount * 2);
}
