import '../entities/stock_item.dart';
import '../repositories/stock_repository.dart';

class GetStockItems {
  final StockRepository _repository;

  const GetStockItems(this._repository);

  Future<List<StockItem>> call() => _repository.getStockItems();
}

class AddStockItem {
  final StockRepository _repository;

  const AddStockItem(this._repository);

  Future<void> call(StockItem item) => _repository.addStockItem(item);
}

class UpdateStockItem {
  final StockRepository _repository;

  const UpdateStockItem(this._repository);

  Future<void> call(StockItem item) => _repository.updateStockItem(item);
}

class DeleteStockItem {
  final StockRepository _repository;

  const DeleteStockItem(this._repository);

  Future<void> call(String id) => _repository.deleteStockItem(id);
}
