import '../models/stock_item_model.dart';

/// Local in-memory data source seeded with sample stock items.
abstract class StockLocalDataSource {
  Future<List<StockItemModel>> getItems();
  Future<void> addItem(StockItemModel item);
  Future<void> updateItem(StockItemModel item);
  Future<void> deleteItem(String id);
}

class StockLocalDataSourceImpl implements StockLocalDataSource {
  final List<StockItemModel> _items = [
    StockItemModel(
      id: 'stk-1',
      name: 'Wireless Mechanical Keyboard',
      sku: 'TECH-101',
      category: 'Electronics',
      quantity: 24,
      unitPrice: 89.99,
      minThreshold: 10,
      updatedAt: DateTime(2026, 12, 30),
    ),
    StockItemModel(
      id: 'stk-2',
      name: 'USB-C Hub 7-in-1',
      sku: 'TECH-204',
      category: 'Accessories',
      quantity: 6,
      unitPrice: 34.50,
      minThreshold: 10,
      updatedAt: DateTime(2026, 12, 29),
    ),
    StockItemModel(
      id: 'stk-3',
      name: 'Ergonomic Laptop Stand',
      sku: 'OFF-302',
      category: 'Office',
      quantity: 18,
      unitPrice: 45.00,
      minThreshold: 8,
      updatedAt: DateTime(2026, 12, 28),
    ),
    StockItemModel(
      id: 'stk-4',
      name: 'Noise Cancelling Headphones',
      sku: 'AUD-410',
      category: 'Audio',
      quantity: 4,
      unitPrice: 199.00,
      minThreshold: 6,
      updatedAt: DateTime(2026, 12, 27),
    ),
  ];

  @override
  Future<List<StockItemModel>> getItems() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<void> addItem(StockItemModel item) async {
    _items.insert(0, item);
  }

  @override
  Future<void> updateItem(StockItemModel item) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
  }
}
