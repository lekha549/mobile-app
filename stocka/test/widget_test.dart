import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocka/core/utils/input_validators.dart';
import 'package:stocka/features/stock/data/datasources/stock_local_datasource.dart';
import 'package:stocka/features/stock/data/repositories/stock_repository_impl.dart';
import 'package:stocka/features/stock/domain/usecases/stock_usecases.dart';
import 'package:stocka/features/stock/presentation/controllers/stock_controller.dart';
import 'package:stocka/features/stock/presentation/pages/login_page.dart';
import 'package:stocka/features/stock/presentation/pages/signup_page.dart';
import 'package:stocka/features/stock/presentation/pages/splash_page.dart';
import 'package:stocka/features/stock/presentation/pages/stock_dashboard_page.dart';

StockController _createController() {
  final ds = StockLocalDataSourceImpl();
  final repo = StockRepositoryImpl(ds);
  return StockController(
    getStockItems: GetStockItems(repo),
    addStockItem: AddStockItem(repo),
    updateStockItem: UpdateStockItem(repo),
    deleteStockItem: DeleteStockItem(repo),
  );
}

void main() {
  test('InputValidators rejects negative and invalid values', () {
    expect(InputValidators.nonNegativeInt('-1'), isNotNull);
    expect(InputValidators.nonNegativeInt('abc'), isNotNull);
    expect(InputValidators.nonNegativeInt('5'), isNull);
    expect(InputValidators.requiredText(''), isNotNull);
    expect(InputValidators.email('invalid'), isNotNull);
    expect(InputValidators.email('user@stocka.app'), isNull);
  });

  testWidgets('SplashPage renders logo, tagline, and progress indicator',
      (tester) async {
    final controller = _createController();
    await tester.pumpWidget(MaterialApp(home: SplashPage(controller: controller)));
    expect(find.text('Stocka'), findsOneWidget);
    expect(find.text('Smart Inventory, Safer Communities'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('LoginPage renders email, password, and action buttons',
      (tester) async {
    final controller = _createController();
    await tester.pumpWidget(MaterialApp(home: LoginPage(controller: controller)));
    expect(find.text('Welcome to Stocka'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
  });

  testWidgets('SignupPage renders all registration fields', (tester) async {
    final controller = _createController();
    await tester.pumpWidget(MaterialApp(home: SignupPage(controller: controller)));
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('StockDashboardPage renders metrics and 5-tab navigation',
      (tester) async {
    final controller = _createController();
    await tester.pumpWidget(
      MaterialApp(home: StockDashboardPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Stock'), findsOneWidget);
    expect(find.text('Available Items'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.text('Expired Items'), findsOneWidget);
    expect(find.text('Recent Activities'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Safety Guide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
