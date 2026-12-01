import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:hardware_management_system/features/customers/domain/entities/customer.dart';
import 'package:hardware_management_system/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:hardware_management_system/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:hardware_management_system/features/orders/data/repositories/order_repository_impl.dart';
import 'package:hardware_management_system/features/orders/domain/entities/order_line_item.dart';
import 'package:hardware_management_system/features/orders/domain/entities/purchase_order.dart';
import 'package:hardware_management_system/features/orders/domain/entities/sales_order.dart';
import 'package:hardware_management_system/features/products/data/repositories/product_repository_impl.dart';
import 'package:hardware_management_system/features/products/domain/entities/product.dart';
import 'package:hardware_management_system/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:hardware_management_system/features/profile/domain/entities/app_settings.dart';
import 'package:hardware_management_system/features/profile/domain/entities/role_permission.dart';
import 'package:hardware_management_system/features/reports/data/repositories/report_repository_impl.dart';
import 'package:hardware_management_system/features/stock_adjustment/data/repositories/stock_adjustment_repository_impl.dart';
import 'package:hardware_management_system/features/suppliers/data/repositories/supplier_repository_impl.dart';
import 'package:hardware_management_system/features/suppliers/domain/entities/supplier.dart';

import '../../support/fake_firestore_service.dart';

void main() {
  late FakeFirestoreService fakeFirestore;

  setUp(() {
    fakeFirestore = FakeFirestoreService();
  });

  test('DashboardRepositoryImpl reads and watches summary', () async {
    fakeFirestore.seed('dashboard_stats', 'global', {
      'purchaseOrderCount': 12,
      'customerCount': 40,
      'invoiceCount': 18,
      'supplierCount': 7,
      'grossRevenue': 9500.0,
      'netMarginPercent': 24.5,
      'salesSeries': [
        {'date': '2026-12-01', 'amount': 1200.0},
      ],
    });

    final repo = DashboardRepositoryImpl(firestoreService: fakeFirestore);
    final summary = await repo.getSummary();
    expect(summary.purchaseOrderCount, 12);
    expect(summary.grossRevenue, 9500.0);

    final streamed = await repo.watchSummary().first;
    expect(streamed.customerCount, 40);
  });

  test('ProductRepositoryImpl performs CRUD operations', () async {
    final repo = ProductRepositoryImpl(firestoreService: fakeFirestore);
    final id = await repo.createProduct(
      const Product(
        id: 'p_1',
        name: 'Cordless Drill',
        category: 'Power Tools',
        brand: 'DeWalt',
        sku: 'DW-101',
        purchasePrice: 90,
        sellingPrice: 140,
        stockQuantity: 25,
        status: 'In Stock',
      ),
    );

    expect(id, 'p_1');
    final fetched = await repo.getProductById('p_1');
    expect(fetched?.name, 'Cordless Drill');

    await repo.updateProduct(
      const Product(
        id: 'p_1',
        name: 'Cordless Drill Pro',
        category: 'Power Tools',
        brand: 'DeWalt',
        sku: 'DW-101',
        purchasePrice: 95,
        sellingPrice: 155,
        stockQuantity: 30,
        status: 'In Stock',
      ),
    );
    expect((await repo.getProducts()).single.name, 'Cordless Drill Pro');

    await repo.deleteProduct('p_1');
    expect(await repo.getProducts(), isEmpty);
  });

  test('CustomerRepositoryImpl and SupplierRepositoryImpl perform CRUD', () async {
    final customerRepo = CustomerRepositoryImpl(firestoreService: fakeFirestore);
    await customerRepo.createCustomer(
      const Customer(
        id: 'c_1',
        name: 'Acme Builders',
        phone: '+1 555 0100',
        email: 'acme@example.com',
        address: '10 Main St',
        city: 'Chicago',
        state: 'IL',
        pincode: '60601',
      ),
    );
    expect((await customerRepo.getCustomerById('c_1'))?.city, 'Chicago');
    await customerRepo.deleteCustomer('c_1');
    expect(await customerRepo.getCustomers(), isEmpty);

    final supplierRepo = SupplierRepositoryImpl(firestoreService: fakeFirestore);
    await supplierRepo.createSupplier(
      const Supplier(
        id: 's_1',
        name: 'Steel Corp',
        contactPerson: 'Jane',
        phone: '+1 555 0200',
        email: 'steel@example.com',
        address: '20 Depot Rd',
        city: 'Detroit',
        state: 'MI',
        pincode: '48201',
        isPreferred: true,
      ),
    );
    expect((await supplierRepo.getSupplierById('s_1'))?.isPreferred, isTrue);
    await supplierRepo.deleteSupplier('s_1');
    expect(await supplierRepo.getSuppliers(), isEmpty);
  });

  test('InventoryRepositoryImpl and StockAdjustmentRepositoryImpl track stock', () async {
    fakeFirestore.seed('warehouses', 'wh-main', {
      'name': 'Main Depot',
      'location': 'Bay 4',
      'status': 'Operational',
      'totalUnits': 50,
      'availableUnits': 45,
      'reservedUnits': 5,
      'lowStockSkuCount': 1,
    });
    fakeFirestore.seed('products', 'p_1', {
      'name': 'Bolts',
      'stockQuantity': 20,
      'minStockLevel': 10,
    });
    fakeFirestore.seed('inventory', 'p_1_wh-main', {
      'productId': 'p_1',
      'productName': 'Bolts',
      'sku': 'B-1',
      'warehouseId': 'wh-main',
      'warehouseName': 'Main Depot',
      'availableQty': 20,
      'minimumQty': 10,
    });

    final invRepo = InventoryRepositoryImpl(firestoreService: fakeFirestore);
    expect((await invRepo.getWarehouseById('wh-main'))?.name, 'Main Depot');
    expect((await invRepo.watchInventory().first).single.availableQty, 20);

    final adjRepo = StockAdjustmentRepositoryImpl(
      firestoreService: fakeFirestore,
    );
    await adjRepo.applyAdjustment(
      productId: 'p_1',
      warehouseId: 'wh-main',
      quantity: 5,
      adjustmentType: 'add',
      reason: 'Restock',
    );
    expect((await invRepo.watchInventory().first).single.availableQty, 25);
    expect((await adjRepo.watchHistory(productId: 'p_1').first).single.newQty, 25);
  });

  test('OrderRepositoryImpl manages sales and purchase orders', () async {
    final repo = OrderRepositoryImpl(firestoreService: fakeFirestore);
    await repo.createSalesOrder(
      const SalesOrder(
        id: 'so_1',
        orderNumber: '#SO-1',
        customerId: 'c_1',
        customerName: 'Acme',
        status: 'Pending',
        items: [
          OrderLineItem(
            productId: 'p_1',
            productName: 'Drill',
            quantity: 2,
            unitPrice: 100,
            lineTotal: 200,
          ),
        ],
        subtotal: 200,
        grandTotal: 216,
      ),
    );
    await repo.updateSalesOrderStatus('so_1', 'Delivered');
    expect((await repo.watchSalesOrders().first).single.status, 'Delivered');

    await repo.createPurchaseOrder(
      const PurchaseOrder(
        id: 'po_1',
        poNumber: 'PO-1',
        supplierId: 's_1',
        supplierName: 'Steel Corp',
        status: 'Approved',
        items: [],
        subtotal: 500,
        grandTotal: 542.5,
      ),
    );
    expect((await repo.watchPurchaseOrders().first).single.poNumber, 'PO-1');
    await repo.deletePurchaseOrder('po_1');
    expect(await repo.watchPurchaseOrders().first, isEmpty);
  });

  test('ReportRepositoryImpl and ProfileRepositoryImpl read/update data', () async {
    fakeFirestore.seed('dashboard_stats', 'global', {
      'grossRevenue': 5000.0,
      'netMarginPercent': 30.0,
    });
    fakeFirestore.seed('products', 'p_1', {
      'category': 'Power Tools',
      'sellingPrice': 100.0,
      'stockQuantity': 10,
    });
    fakeFirestore.seed('roles', 'admin', {
      'name': 'Admin',
      'permissions': {'manageProducts': true},
    });
    fakeFirestore.seed('users', 'u_1', {
      'name': 'Eleanor',
      'email': 'e@sf.com',
      'role': 'Admin',
    });

    final reportRepo = ReportRepositoryImpl(firestoreService: fakeFirestore);
    final summary = await reportRepo.getReportSummary('sales');
    expect(summary.grossRevenue, 5000.0);
    expect(summary.categoryBreakdown.single.category, 'Power Tools');

    final profileRepo = ProfileRepositoryImpl(firestoreService: fakeFirestore);
    await profileRepo.updateUserProfile(uid: 'u_1', name: 'Eleanor Vance');
    expect((await profileRepo.watchUsers().first).single.name, 'Eleanor Vance');

    await profileRepo.saveRolePermissions(
      const RolePermission(
        id: 'admin',
        name: 'Admin',
        permissions: {'manageProducts': true, 'manageUsers': true},
      ),
    );
    final role = await profileRepo.watchRolePermissions('admin').first;
    expect(role?.can('manageUsers'), isTrue);

    await profileRepo.saveSettings(
      'u_1',
      const AppSettings(currency: 'INR', inventoryAlerts: true),
    );
    final settings = await profileRepo.getSettings('u_1');
    expect(settings.currency, 'INR');
    expect(settings.inventoryAlerts, isTrue);
  });
}
