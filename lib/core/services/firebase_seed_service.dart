import 'package:cloud_firestore/cloud_firestore.dart';

/// Seeds all initial StockForge Cloud Firestore collections ("tables")
/// with starter documents matching the app's schema.
///
/// Each write uses deterministic IDs with `SetOptions(merge: true)` so
/// running [seedAll] multiple times is safe and idempotent.
class FirebaseSeedService {
  FirebaseSeedService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Creates and populates all 14 StockForge collections in Firestore.
  Future<void> seedAll() async {
    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();

    _seedRoles(batch, now);
    _seedWarehouses(batch, now);
    _seedSuppliers(batch, now);
    _seedCustomers(batch, now);
    _seedProducts(batch, now);
    _seedInventory(batch, now);
    _seedStockAdjustments(batch, now);
    _seedSalesOrders(batch, now);
    _seedPurchaseOrders(batch, now);
    _seedInvoices(batch, now);
    _seedNotifications(batch, now);
    _seedDashboardStats(batch, now);

    await batch.commit();
  }

  /// Creates the user profile and default settings document for a signed-in user.
  Future<void> seedUserProfileAndSettings({
    required String uid,
    required String name,
    required String email,
    String role = 'Admin',
    String phone = '',
  }) async {
    final now = FieldValue.serverTimestamp();
    final batch = _firestore.batch();

    batch.set(_firestore.collection('users').doc(uid), {
      'id': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatarUrl': '',
      'isActive': true,
      'createdAt': now,
      'updatedAt': now,
    }, SetOptions(merge: true));

    batch.set(_firestore.collection('app_settings').doc(uid), {
      'language': 'English (US)',
      'currency': 'USD',
      'orderNotifications': true,
      'deliveryNotifications': true,
      'inventoryAlerts': false,
      'updatedAt': now,
    }, SetOptions(merge: true));

    await batch.commit();
  }

  void _seedRoles(WriteBatch batch, FieldValue now) {
    final roles = <String, Map<String, dynamic>>{
      'admin': {
        'id': 'admin',
        'name': 'Admin',
        'permissions': {
          'manageProducts': true,
          'manageInventory': true,
          'manageSuppliers': true,
          'manageCustomers': true,
          'managePurchaseOrders': true,
          'manageSalesOrders': true,
          'manageInvoices': true,
          'manageDeliveries': true,
          'viewReports': true,
          'manageUsers': true,
          'manageSettings': true,
        },
        'updatedAt': now,
      },
      'manager': {
        'id': 'manager',
        'name': 'Manager',
        'permissions': {
          'manageProducts': true,
          'manageInventory': true,
          'manageSuppliers': true,
          'manageCustomers': true,
          'managePurchaseOrders': true,
          'manageSalesOrders': true,
          'manageInvoices': true,
          'manageDeliveries': true,
          'viewReports': true,
          'manageUsers': false,
          'manageSettings': false,
        },
        'updatedAt': now,
      },
      'staff': {
        'id': 'staff',
        'name': 'Staff',
        'permissions': {
          'manageProducts': true,
          'manageInventory': true,
          'manageSuppliers': false,
          'manageCustomers': false,
          'managePurchaseOrders': false,
          'manageSalesOrders': true,
          'manageInvoices': false,
          'manageDeliveries': true,
          'viewReports': false,
          'manageUsers': false,
          'manageSettings': false,
        },
        'updatedAt': now,
      },
      'viewer': {
        'id': 'viewer',
        'name': 'Viewer',
        'permissions': {
          'manageProducts': false,
          'manageInventory': false,
          'manageSuppliers': false,
          'manageCustomers': false,
          'managePurchaseOrders': false,
          'manageSalesOrders': false,
          'manageInvoices': false,
          'manageDeliveries': false,
          'viewReports': true,
          'manageUsers': false,
          'manageSettings': false,
        },
        'updatedAt': now,
      },
    };

    for (final entry in roles.entries) {
      batch.set(
        _firestore.collection('roles').doc(entry.key),
        entry.value,
        SetOptions(merge: true),
      );
    }
  }

  void _seedWarehouses(WriteBatch batch, FieldValue now) {
    final warehouses = <String, Map<String, dynamic>>{
      'wh-main': {
        'id': 'wh-main',
        'name': 'Main Depot Warehouse (Zone A)',
        'location': 'Bay 4, Logistics Boulevard',
        'status': 'Operational',
        'totalUnits': 1420,
        'availableUnits': 1340,
        'reservedUnits': 80,
        'lowStockSkuCount': 14,
        'aisles': [
          {
            'name': 'Aisle 1 - Power Tools',
            'itemCount': 320,
            'capacityPercent': 92,
          },
          {
            'name': 'Aisle 2 - Hand Tools & Fasteners',
            'itemCount': 640,
            'capacityPercent': 78,
          },
          {
            'name': 'Aisle 3 - Plumbing & Electrical',
            'itemCount': 460,
            'capacityPercent': 84,
          },
        ],
        'updatedAt': now,
      },
      'wh-north': {
        'id': 'wh-north',
        'name': 'North Distribution Center (Zone B)',
        'location': '18 North Freight Corridor',
        'status': 'Operational',
        'totalUnits': 680,
        'availableUnits': 650,
        'reservedUnits': 30,
        'lowStockSkuCount': 4,
        'aisles': [
          {
            'name': 'Aisle 1 - Heavy Machinery',
            'itemCount': 280,
            'capacityPercent': 74,
          },
          {
            'name': 'Aisle 2 - Steel & Pipes',
            'itemCount': 400,
            'capacityPercent': 81,
          },
        ],
        'updatedAt': now,
      },
      'wh-south': {
        'id': 'wh-south',
        'name': 'South Retail Store (Zone C)',
        'location': '205 South Hardware Ave',
        'status': 'Operational',
        'totalUnits': 390,
        'availableUnits': 375,
        'reservedUnits': 15,
        'lowStockSkuCount': 2,
        'aisles': [
          {
            'name': 'Aisle 1 - Retail Counter Stock',
            'itemCount': 390,
            'capacityPercent': 65,
          },
        ],
        'updatedAt': now,
      },
    };

    for (final entry in warehouses.entries) {
      batch.set(
        _firestore.collection('warehouses').doc(entry.key),
        entry.value,
        SetOptions(merge: true),
      );
    }
  }

  void _seedSuppliers(WriteBatch batch, FieldValue now) {
    batch.set(_firestore.collection('suppliers').doc('sup_001'), {
      'id': 'sup_001',
      'name': 'Global Hardware Solutions',
      'nameLower': 'global hardware solutions',
      'contactPerson': 'John Doe',
      'phone': '+1 (555) 012-3456',
      'email': 'contact@globalhw.com',
      'website': 'www.globalhardware.com',
      'gstNumber': '29AAAAA0000A1Z5',
      'panNumber': 'ABCDE1234F',
      'paymentTerms': 'Net 30',
      'deliveryTime': '3-5 Days',
      'preferredPayment': 'Bank Transfer',
      'address': '123 Industrial Way, Logistics Park',
      'city': 'Chicago',
      'state': 'Illinois',
      'pincode': '60601',
      'isPreferred': true,
      'createdAt': now,
      'updatedAt': now,
    }, SetOptions(merge: true));
  }

  void _seedCustomers(WriteBatch batch, FieldValue now) {
    batch.set(_firestore.collection('customers').doc('cust_001'), {
      'id': 'cust_001',
      'name': 'Global Hardware Supplies Ltd',
      'nameLower': 'global hardware supplies ltd',
      'phone': '+1 (555) 123-4567',
      'email': 'contact@globalhw.com',
      'gstNumber': '22AAAAA0000A1Z5',
      'address': '123 Industrial Way, Suite 400',
      'city': 'Chicago',
      'state': 'Illinois',
      'pincode': '60601',
      'createdAt': now,
      'updatedAt': now,
    }, SetOptions(merge: true));
  }

  void _seedProducts(WriteBatch batch, FieldValue now) {
    final products = <String, Map<String, dynamic>>{
      'prod_001': {
        'id': 'prod_001',
        'name': 'Precision Drill Set',
        'nameLower': 'precision drill set',
        'category': 'Power Tools',
        'brand': 'DeWalt',
        'sku': 'DW-20V-MAX',
        'purchasePrice': 110.00,
        'sellingPrice': 189.00,
        'stockQuantity': 42,
        'minStockLevel': 10,
        'unit': 'units',
        'status': 'In Stock',
        'supplierId': 'sup_001',
        'supplierName': 'Global Hardware Solutions',
        'description': '20V cordless precision drill set with carry case.',
        'imageUrl': '',
        'createdAt': now,
        'updatedAt': now,
      },
      'prod_002': {
        'id': 'prod_002',
        'name': 'Concrete Anchor Bolts',
        'nameLower': 'concrete anchor bolts',
        'category': 'Fasteners',
        'brand': 'Hilti',
        'sku': 'CAB-M12-120',
        'purchasePrice': 18.00,
        'sellingPrice': 32.00,
        'stockQuantity': 45,
        'minStockLevel': 150,
        'unit': 'units',
        'status': 'Low Stock',
        'supplierId': 'sup_001',
        'supplierName': 'Global Hardware Solutions',
        'description': 'M12 x 120mm galvanized concrete anchor bolts.',
        'imageUrl': '',
        'createdAt': now,
        'updatedAt': now,
      },
    };

    for (final entry in products.entries) {
      batch.set(
        _firestore.collection('products').doc(entry.key),
        entry.value,
        SetOptions(merge: true),
      );
    }
  }

  void _seedInventory(WriteBatch batch, FieldValue now) {
    final items = <String, Map<String, dynamic>>{
      'prod_001_wh-main': {
        'id': 'prod_001_wh-main',
        'productId': 'prod_001',
        'productName': 'Precision Drill Set',
        'subtitle': 'DeWalt 20V Max Series',
        'sku': 'DW-20V-MAX',
        'warehouseId': 'wh-main',
        'warehouseName': 'Main Depot Warehouse (Zone A)',
        'availableQty': 42,
        'reservedQty': 0,
        'minimumQty': 10,
        'unit': 'Units',
        'status': 'IN STOCK',
        'updatedAt': now,
      },
      'prod_002_wh-main': {
        'id': 'prod_002_wh-main',
        'productId': 'prod_002',
        'productName': 'Concrete Anchor Bolts',
        'subtitle': 'M12 x 120mm Galvanized',
        'sku': 'CAB-M12-120',
        'warehouseId': 'wh-main',
        'warehouseName': 'Main Depot Warehouse (Zone A)',
        'availableQty': 45,
        'reservedQty': 0,
        'minimumQty': 150,
        'unit': 'Units',
        'status': 'LOW STOCK',
        'updatedAt': now,
      },
    };

    for (final entry in items.entries) {
      batch.set(
        _firestore.collection('inventory').doc(entry.key),
        entry.value,
        SetOptions(merge: true),
      );
    }
  }

  void _seedStockAdjustments(WriteBatch batch, FieldValue now) {
    batch.set(
      _firestore.collection('stock_adjustments').doc('adj_001'),
      {
        'id': 'adj_001',
        'productId': 'prod_001',
        'productName': 'Precision Drill Set',
        'sku': 'DW-20V-MAX',
        'warehouseId': 'wh-main',
        'warehouseName': 'Main Depot Warehouse (Zone A)',
        'adjustmentType': 'add',
        'quantity': 42,
        'previousQty': 0,
        'newQty': 42,
        'reason': 'Initial opening stock',
        'adjustedByUserId': 'system',
        'adjustedByName': 'System Seed',
        'createdAt': now,
      },
      SetOptions(merge: true),
    );
  }

  void _seedSalesOrders(WriteBatch batch, FieldValue now) {
    batch.set(
      _firestore.collection('sales_orders').doc('so_2001'),
      {
        'id': 'so_2001',
        'orderNumber': '#SO-2001',
        'customerId': 'cust_001',
        'customerName': 'Global Hardware Supplies Ltd',
        'deliveryAddress': '123 Industrial Way, Suite 400, Chicago, IL 60601',
        'orderDate': now,
        'deliveryDate': now,
        'status': 'Pending',
        'items': [
          {
            'productId': 'prod_001',
            'productName': 'Precision Drill Set',
            'sku': 'DW-20V-MAX',
            'quantity': 5,
            'unitPrice': 189.00,
            'lineTotal': 945.00,
          },
        ],
        'subtotal': 945.00,
        'taxRate': 0.08,
        'taxAmount': 75.60,
        'discountAmount': 0.00,
        'grandTotal': 1020.60,
        'invoiceId': 'inv_5001',
        'notes': 'Deliver to loading dock B',
        'createdBy': 'system',
        'createdAt': now,
        'updatedAt': now,
      },
      SetOptions(merge: true),
    );
  }

  void _seedPurchaseOrders(WriteBatch batch, FieldValue now) {
    batch.set(
      _firestore.collection('purchase_orders').doc('po_1024'),
      {
        'id': 'po_1024',
        'poNumber': 'PO-2024-8991',
        'supplierId': 'sup_001',
        'supplierName': 'Global Hardware Solutions',
        'issueDate': now,
        'expectedDeliveryDate': now,
        'status': 'Approved',
        'paymentStatus': 'Partially Paid',
        'items': [
          {
            'productId': 'prod_001',
            'productName': 'Precision Drill Set',
            'sku': 'DW-20V-MAX',
            'quantity': 20,
            'unitPrice': 110.00,
            'lineTotal': 2200.00,
          },
        ],
        'subtotal': 2200.00,
        'discountPercent': 5.0,
        'discountAmount': 110.00,
        'taxPercent': 8.5,
        'taxAmount': 177.65,
        'shippingCost': 250.00,
        'grandTotal': 2517.65,
        'notes': 'Standard freight shipment',
        'isDraft': false,
        'createdBy': 'system',
        'createdAt': now,
        'updatedAt': now,
      },
      SetOptions(merge: true),
    );
  }

  void _seedInvoices(WriteBatch batch, FieldValue now) {
    batch.set(_firestore.collection('invoices').doc('inv_5001'), {
      'id': 'inv_5001',
      'invoiceNumber': 'INV-2023-001',
      'salesOrderId': 'so_2001',
      'salesOrderNumber': '#SO-2001',
      'customerId': 'cust_001',
      'customerName': 'Global Hardware Supplies Ltd',
      'customerPhone': '+1 (555) 123-4567',
      'customerEmail': 'contact@globalhw.com',
      'invoiceDate': now,
      'dueDate': now,
      'status': 'Unpaid',
      'items': [
        {
          'productId': 'prod_001',
          'productName': 'Precision Drill Set',
          'quantity': 5,
          'unitPrice': 189.00,
          'lineTotal': 945.00,
        },
      ],
      'subtotal': 945.00,
      'taxPercent': 8.0,
      'taxAmount': 75.60,
      'discountAmount': 0.00,
      'grandTotal': 1020.60,
      'paidAt': null,
      'createdAt': now,
    }, SetOptions(merge: true));
  }

  void _seedNotifications(WriteBatch batch, FieldValue now) {
    batch.set(
      _firestore.collection('notifications').doc('notif_001'),
      {
        'id': 'notif_001',
        'type': 'low_stock',
        'title': 'Low Stock Alert: Concrete Anchor Bolts',
        'body': 'Only 45 units remaining (Minimum: 150)',
        'targetRoute': '/inventory',
        'targetId': 'prod_002',
        'isRead': false,
        'createdAt': now,
      },
      SetOptions(merge: true),
    );
  }

  void _seedDashboardStats(WriteBatch batch, FieldValue now) {
    batch.set(
      _firestore.collection('dashboard_stats').doc('global'),
      {
        'purchaseOrderCount': 1,
        'customerCount': 1,
        'invoiceCount': 1,
        'supplierCount': 1,
        'grossRevenue': 1020.60,
        'netMarginPercent': 28.4,
        'salesSeries': [
          {'date': '2026-11-23', 'amount': 1020.60},
        ],
        'updatedAt': now,
      },
      SetOptions(merge: true),
    );
  }
}
