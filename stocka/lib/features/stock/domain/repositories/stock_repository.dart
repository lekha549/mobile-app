import '../entities/stock_item.dart';

/// Domain repository contract for managing stock items.
abstract class StockRepository {
  Future<List<StockItem>> getStockItems();
  Future<void> addStockItem(StockItem item);
  Future<void> updateStockItem(StockItem item);
  Future<void> deleteStockItem(String id);
}
