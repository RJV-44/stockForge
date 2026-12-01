import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/services/currency_service.dart';
import 'package:hardware_management_system/core/services/firestore_service.dart';
import 'package:hardware_management_system/core/services/storage_service.dart';
import 'package:hardware_management_system/features/customers/presentation/pages/customers_page.dart';
import 'package:hardware_management_system/features/notifications/presentation/pages/notifications_page.dart';
import 'package:hardware_management_system/features/orders/presentation/pages/create_sales_order_page.dart';
import 'package:hardware_management_system/features/profile/presentation/pages/users_page.dart';
import 'package:hardware_management_system/features/reports/presentation/pages/reports_page.dart';
import 'package:provider/provider.dart';

import '../support/fake_firestore_service.dart';

void main() {
  testWidgets('CustomersPage and ReportsPage filter items by search query', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CustomersPage()));

    expect(find.text('Global Hardware Supplies Ltd'), findsOneWidget);
    expect(find.text('Acme Construction Co.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Acme');
    await tester.pump();

    expect(find.text('Acme Construction Co.'), findsOneWidget);
    expect(find.text('Global Hardware Supplies Ltd'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: ReportsPage()));
    await tester.enterText(find.byType(TextField), 'Inventory');
    await tester.pump();

    expect(find.text('Inventory Report'), findsOneWidget);
    expect(find.text('Sales Report'), findsNothing);
  });

  testWidgets('UsersPage filters by search and role modal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: UsersPage()));

    expect(find.text('Eleanor Vance'), findsOneWidget);
    expect(find.text('Marcus Chen'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.filter_list_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();

    expect(find.text('Eleanor Vance'), findsOneWidget);
    expect(find.text('Marcus Chen'), findsNothing);
  });

  testWidgets('NotificationsPage renders and marks unread alerts as read', (
    WidgetTester tester,
  ) async {
    final fakeFirestore = FakeFirestoreService();
    fakeFirestore.seed('notifications', 'n_1', {
      'title': 'Low Stock: Drill Bits',
      'body': 'Only 3 remaining',
      'isRead': false,
    });

    await tester.pumpWidget(
      Provider<FirestoreService>.value(
        value: fakeFirestore,
        child: const MaterialApp(home: NotificationsPage()),
      ),
    );
    await tester.pump();

    expect(find.text('Low Stock: Drill Bits'), findsOneWidget);
    await tester.tap(find.text('Low Stock: Drill Bits'));
    await tester.pump();

    final updated = await fakeFirestore.getById('notifications', 'n_1');
    expect(updated?['isRead'], isTrue);
  });

  testWidgets('CreateSalesOrderPage validates and saves order to FirestoreService', (
    WidgetTester tester,
  ) async {
    final fakeFirestore = FakeFirestoreService();
    fakeFirestore.seed('customers', 'cust_1', {
      'name': 'Acme Builders',
      'address': '100 Main St',
    });
    fakeFirestore.seed('products', 'prod_1', {
      'name': 'Hammer Drill',
      'sku': 'HD-1',
      'sellingPrice': 120.0,
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<FirestoreService>.value(value: fakeFirestore),
          ChangeNotifierProvider<CurrencyService>(
            create: (_) => CurrencyService(
              storageService: InMemoryStorageService(),
            ),
          ),
        ],
        child: const MaterialApp(home: CreateSalesOrderPage()),
      ),
    );
    await tester.pump();

    // Select customer
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acme Builders').last);
    await tester.pumpAndSettle();

    // Select product
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hammer Drill').last);
    await tester.pumpAndSettle();

    // Submit
    final submitButton = find.widgetWithText(
      ElevatedButton,
      'Create Sales Order',
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    final saved = await fakeFirestore.list('sales_orders');
    expect(saved.length, 1);
    expect(saved.single['customerName'], 'Acme Builders');
    expect(saved.single['grandTotal'], closeTo(129.6, 0.01));
  });
}
