/// Core domain entity representing a stock/inventory item.
class StockItem {
  final String id;
  final String name;
  final String sku;
  final String category;
  final int quantity;
  final double unitPrice;
  final int minThreshold;
  final DateTime updatedAt;

  const StockItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.minThreshold,
    required this.updatedAt,
  });

  double get totalValue => quantity * unitPrice;

  bool get isLowStock => quantity <= minThreshold;

  StockItem copyWith({
    String? id,
    String? name,
    String? sku,
    String? category,
    int? quantity,
    double? unitPrice,
    int? minThreshold,
    DateTime? updatedAt,
  }) {
    return StockItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      minThreshold: minThreshold ?? this.minThreshold,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
