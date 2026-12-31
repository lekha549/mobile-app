import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/services/firebase_service.dart';
import 'core/theme/app_theme.dart';
import 'features/stock/data/datasources/stock_local_datasource.dart';
import 'features/stock/data/repositories/stock_repository_impl.dart';
import 'features/stock/domain/usecases/stock_usecases.dart';
import 'features/stock/presentation/controllers/stock_controller.dart';
import 'features/stock/presentation/pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  final dataSource = StockLocalDataSourceImpl();
  final repository = StockRepositoryImpl(dataSource);
  final controller = StockController(
    getStockItems: GetStockItems(repository),
    addStockItem: AddStockItem(repository),
    updateStockItem: UpdateStockItem(repository),
    deleteStockItem: DeleteStockItem(repository),
  );

  runApp(StockaApp(controller: controller));
}

/// Root widget for the Stocka Flutter application.
class StockaApp extends StatelessWidget {
  final StockController controller;

  const StockaApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: SplashPage(controller: controller),
    );
  }
}
