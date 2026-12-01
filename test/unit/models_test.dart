import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/features/customers/data/models/customer_model.dart';
import 'package:hardware_management_system/features/dashboard/data/models/dashboard_stats_model.dart';
import 'package:hardware_management_system/features/inventory/data/models/inventory_item_model.dart';
import 'package:hardware_management_system/features/inventory/data/models/warehouse_model.dart';
import 'package:hardware_management_system/features/orders/data/models/purchase_order_model.dart';
import 'package:hardware_management_system/features/orders/data/models/sales_order_model.dart';
import 'package:hardware_management_system/features/products/data/models/product_model.dart';
import 'package:hardware_management_system/features/profile/data/models/role_permission_model.dart';
import 'package:hardware_management_system/features/profile/domain/entities/app_settings.dart';
import 'package:hardware_management_system/features/reports/data/models/invoice_model.dart';
import 'package:hardware_management_system/features/stock_adjustment/data/models/stock_adjustment_model.dart';
import 'package:hardware_management_system/features/suppliers/data/models/supplier_model.dart';

void main() {
  group('Domain & Data Models', () {
    test('DashboardStatsModel round-trips map data', () {
      final model = DashboardStatsModel.fromMap({
        'purchaseOrderCount': 24,
        'customerCount': 1248,
        'invoiceCount': 356,
        'supplierCount': 86,
        'grossRevenue': 42850.0,
        'netMarginPercent': 28.4,
        'salesSeries': [
          {'date': '2026-11-23', 'amount': 5400.0},
        ],
      });
      expect(model.purchaseOrderCount, 24);
      expect(model.salesSeries.single.amount, 5400.0);
      expect(model.toMap()['grossRevenue'], 42850.0);
    });

    test('ProductModel, CustomerModel, and SupplierModel map cleanly', () {
      final product = ProductModel.fromMap({
        'name': 'Drill',
        'category': 'Power Tools',
        'brand': 'DeWalt',
        'sku': 'DW-1',
        'purchasePrice': 100,
        'sellingPrice': 150,
        'stockQuantity': 5,
        'minStockLevel': 10,
      }, id: 'p1');
      expect(product.id, 'p1');
      expect(product.status, 'Low Stock');
      expect(product.toMap()['nameLower'], 'drill');

      final customer = CustomerModel.fromMap({
        'name': 'Acme Co',
        'phone': '5551234',
        'email': 'a@acme.com',
        'address': '1 Main',
        'city': 'Chicago',
        'state': 'IL',
        'pincode': '60601',
      }, id: 'c1');
      expect(customer.toMap()['nameLower'], 'acme co');

      final supplier = SupplierModel.fromMap({
        'name': 'Global Hardware',
        'contactPerson': 'John',
        'phone': '5550000',
        'email': 's@gh.com',
        'address': '10 Way',
        'city': 'Chicago',
        'state': 'IL',
        'pincode': '60601',
        'isPreferred': true,
      }, id: 's1');
      expect(supplier.isPreferred, isTrue);
      expect(supplier.toMap()['isPreferred'], isTrue);
    });

    test('InventoryItemModel, WarehouseModel, and StockAdjustmentModel map cleanly', () {
      final inv = InventoryItemModel.fromMap({
        'productId': 'p1',
        'productName': 'Bolts',
        'sku': 'B-1',
        'warehouseId': 'wh-main',
        'warehouseName': 'Main Depot',
        'availableQty': 0,
        'minimumQty': 50,
      }, id: 'p1_wh-main');
      expect(inv.status, 'OUT OF STOCK');

      final wh = WarehouseModel.fromMap({
        'name': 'Main Depot',
        'location': 'Bay 4',
        'status': 'Operational',
        'totalUnits': 100,
        'availableUnits': 90,
        'reservedUnits': 10,
        'lowStockSkuCount': 2,
        'aisles': [
          {'name': 'Aisle 1', 'itemCount': 100, 'capacityPercent': 80},
        ],
      }, id: 'wh-main');
      expect(wh.aisles.single.capacityPercent, 80);

      final adj = StockAdjustmentModel.fromMap({
        'productId': 'p1',
        'warehouseId': 'wh-main',
        'adjustmentType': 'add',
        'quantity': 10,
        'previousQty': 5,
        'newQty': 15,
        'reason': 'Restock',
      }, id: 'adj1');
      expect(adj.newQty, 15);
    });

    test('SalesOrderModel, PurchaseOrderModel, InvoiceModel, and Profile models map cleanly', () {
      final so = SalesOrderModel.fromMap({
        'orderNumber': '#SO-1',
        'customerId': 'c1',
        'customerName': 'Acme',
        'status': 'Pending',
        'items': [
          {
            'productId': 'p1',
            'productName': 'Drill',
            'quantity': 2,
            'unitPrice': 50,
          },
        ],
        'subtotal': 100,
        'grandTotal': 108,
      }, id: 'so1');
      expect(so.items.single.lineTotal, 100.0);

      final po = PurchaseOrderModel.fromMap({
        'poNumber': 'PO-1',
        'supplierId': 's1',
        'supplierName': 'Global',
        'status': 'Approved',
        'items': [],
        'subtotal': 200,
        'grandTotal': 217,
      }, id: 'po1');
      expect(po.poNumber, 'PO-1');

      final inv = InvoiceModel.fromMap({
        'invoiceNumber': 'INV-1',
        'salesOrderId': 'so1',
        'salesOrderNumber': '#SO-1',
        'customerId': 'c1',
        'customerName': 'Acme',
        'status': 'Unpaid',
        'items': [],
        'subtotal': 100,
        'grandTotal': 108,
      }, id: 'inv1');
      expect(inv.status, 'Unpaid');

      final role = RolePermissionModel.fromMap({
        'name': 'Admin',
        'permissions': {'manageProducts': true},
      }, id: 'admin');
      expect(role.can('manageProducts'), isTrue);

      final settings = AppSettings.fromMap({'currency': 'INR'});
      expect(settings.currency, 'INR');
      expect(settings.toMap()['language'], 'English (US)');
    });
  });
}
