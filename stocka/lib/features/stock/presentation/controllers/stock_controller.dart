import 'package:flutter/foundation.dart';
import '../../domain/entities/stock_item.dart';
import '../../domain/usecases/stock_usecases.dart';

/// Represents a Stocka In or Stocka Out transaction.
class StockTransaction {
  final String id;
  final String itemId;
  final String itemName;
  final String type;
  final int quantity;
  final DateTime timestamp;

  const StockTransaction({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.quantity,
    required this.timestamp,
  });
}

/// Presentation controller managing Stocka inventory state.
class StockController extends ChangeNotifier {
  final GetStockItems _getStockItems;
  final AddStockItem _addStockItem;
  final UpdateStockItem _updateStockItem;
  final DeleteStockItem _deleteStockItem;

  StockController({
    required GetStockItems getStockItems,
    required AddStockItem addStockItem,
    required UpdateStockItem updateStockItem,
    required DeleteStockItem deleteStockItem,
  })  : _getStockItems = getStockItems,
        _addStockItem = addStockItem,
        _updateStockItem = updateStockItem,
        _deleteStockItem = deleteStockItem;

  List<StockItem> _items = [];
  final List<StockTransaction> _transactions = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<StockItem> get items => List.unmodifiable(_items);
  List<StockTransaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = _items.map((e) => e.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  List<StockItem> get filteredItems {
    return _items.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.sku.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  int get totalUnits => _items.fold(0, (sum, item) => sum + item.quantity);

  int get lowStockCount => _items.where((item) => item.isLowStock).length;

  double get totalInventoryValue =>
      _items.fold(0.0, (sum, item) => sum + item.totalValue);

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();
    _items = await _getStockItems();
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> addItem(StockItem item) async {
    await _addStockItem(item);
    await loadItems();
  }

  Future<void> adjustQuantity(StockItem item, int delta) async {
    final nextQty = (item.quantity + delta).clamp(0, 999999);
    final actualDelta = nextQty - item.quantity;
    if (actualDelta != 0) {
      _transactions.insert(
        0,
        StockTransaction(
          id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
          itemId: item.id,
          itemName: item.name,
          type: actualDelta > 0 ? 'Stocka In' : 'Stocka Out',
          quantity: actualDelta.abs(),
          timestamp: DateTime.now(),
        ),
      );
    }
    await _updateStockItem(
      item.copyWith(quantity: nextQty, updatedAt: DateTime.now()),
    );
    await loadItems();
  }

  Future<void> deleteItem(String id) async {
    await _deleteStockItem(id);
    await loadItems();
  }
}
