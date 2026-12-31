import '../../domain/entities/stock_item.dart';

/// Data model for [StockItem] with JSON serialization support.
class StockItemModel extends StockItem {
  const StockItemModel({
    required super.id,
    required super.name,
    required super.sku,
    required super.category,
    required super.quantity,
    required super.unitPrice,
    required super.minThreshold,
    required super.updatedAt,
  });

  factory StockItemModel.fromEntity(StockItem item) {
    return StockItemModel(
      id: item.id,
      name: item.name,
      sku: item.sku,
      category: item.category,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      minThreshold: item.minThreshold,
      updatedAt: item.updatedAt,
    );
  }

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    return StockItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      sku: json['sku'] as String,
      category: json['category'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      minThreshold: json['minThreshold'] as int,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'category': category,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'minThreshold': minThreshold,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
