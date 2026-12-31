import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/features/stock/data/datasources/stock_local_datasource.dart';
import 'package:stocka/features/stock/data/repositories/stock_repository_impl.dart';
import 'package:stocka/features/stock/domain/entities/stock_item.dart';
import 'package:stocka/features/stock/domain/usecases/stock_usecases.dart';
import 'package:stocka/features/stock/presentation/controllers/stock_controller.dart';

void main() {
  late StockController controller;

  setUp(() {
    final dataSource = StockLocalDataSourceImpl();
    final repository = StockRepositoryImpl(dataSource);
    controller = StockController(
      getStockItems: GetStockItems(repository),
      addStockItem: AddStockItem(repository),
      updateStockItem: UpdateStockItem(repository),
      deleteStockItem: DeleteStockItem(repository),
    );
  });

  test('loads seeded stock items and filters by search query', () async {
    await controller.loadItems();
    expect(controller.filteredItems.length, 4);

    controller.setSearchQuery('keyboard');
    expect(controller.filteredItems.length, 1);
    expect(controller.filteredItems.first.sku, 'TECH-101');
  });

  test('adds and deletes a stock item', () async {
    await controller.loadItems();
    final initialCount = controller.filteredItems.length;

    final newItem = StockItem(
      id: 'stk-test',
      name: 'Test Monitor',
      sku: 'MON-999',
      category: 'Electronics',
      quantity: 5,
      unitPrice: 250.0,
      minThreshold: 10,
      updatedAt: DateTime(2026, 12, 31),
    );

    await controller.addItem(newItem);
    expect(controller.filteredItems.length, initialCount + 1);

    await controller.deleteItem('stk-test');
    expect(controller.filteredItems.length, initialCount);
  });
}
