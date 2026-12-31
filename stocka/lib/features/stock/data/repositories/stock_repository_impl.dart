import '../../domain/entities/stock_item.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_local_datasource.dart';
import '../models/stock_item_model.dart';

/// Concrete implementation of [StockRepository].
class StockRepositoryImpl implements StockRepository {
  final StockLocalDataSource _localDataSource;

  const StockRepositoryImpl(this._localDataSource);

  @override
  Future<List<StockItem>> getStockItems() => _localDataSource.getItems();

  @override
  Future<void> addStockItem(StockItem item) =>
      _localDataSource.addItem(StockItemModel.fromEntity(item));

  @override
  Future<void> updateStockItem(StockItem item) =>
      _localDataSource.updateItem(StockItemModel.fromEntity(item));

  @override
  Future<void> deleteStockItem(String id) => _localDataSource.deleteItem(id);
}
