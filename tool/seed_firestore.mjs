/**
 * One-time Firestore Seeder for StockForge (project: stockforgeeee)
 *
 * Usage:
 *   1. Download a Service Account key JSON from:
 *      Firebase Console -> Project Settings -> Service accounts -> Generate new private key
 *   2. Save it as `serviceAccountKey.json` in the project root (gitignored).
 *   3. Install firebase-admin once (in a temp folder or tool/):
 *      npm install --prefix tool firebase-admin
 *   4. Run:
 *      node tool/seed_firestore.mjs
 */

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

function findServiceAccountPath() {
  const defaultPath = resolve(process.cwd(), 'serviceAccountKey.json');
  if (existsSync(defaultPath)) return defaultPath;

  const files = readdirSync(process.cwd());
  const adminSdkFile = files.find(
    (f) => f.endsWith('.json') && f.includes('firebase-adminsdk')
  );
  if (adminSdkFile) return resolve(process.cwd(), adminSdkFile);

  console.error(
    'Missing Firebase Service Account key JSON in D:\\flutter_projects\\new\\.\n' +
      '1. Open: https://console.firebase.google.com/project/stockforgeeee/settings/serviceaccounts/adminsdk\n' +
      '2. Click "Generate new private key"\n' +
      '3. Move the downloaded .json file into D:\\flutter_projects\\new\\ (or rename it to serviceAccountKey.json)\n' +
      '4. Re-run: node tool/seed_firestore.mjs'
  );
  process.exit(1);
}

const keyPath = findServiceAccountPath();
const serviceAccount = JSON.parse(readFileSync(keyPath, 'utf8'));

initializeApp({
  credential: cert(serviceAccount),
  projectId: 'stockforgeeee',
});

const db = getFirestore();
const now = FieldValue.serverTimestamp();

async function seedAll() {
  const batch = db.batch();

  // 1. roles
  const roles = {
    admin: {
      id: 'admin',
      name: 'Admin',
      permissions: {
        manageProducts: true,
        manageInventory: true,
        manageSuppliers: true,
        manageCustomers: true,
        managePurchaseOrders: true,
        manageSalesOrders: true,
        manageInvoices: true,
        manageDeliveries: true,
        viewReports: true,
        manageUsers: true,
        manageSettings: true,
      },
      updatedAt: now,
    },
    manager: {
      id: 'manager',
      name: 'Manager',
      permissions: {
        manageProducts: true,
        manageInventory: true,
        manageSuppliers: true,
        manageCustomers: true,
        managePurchaseOrders: true,
        manageSalesOrders: true,
        manageInvoices: true,
        manageDeliveries: true,
        viewReports: true,
        manageUsers: false,
        manageSettings: false,
      },
      updatedAt: now,
    },
    staff: {
      id: 'staff',
      name: 'Staff',
      permissions: {
        manageProducts: true,
        manageInventory: true,
        manageSuppliers: false,
        manageCustomers: false,
        managePurchaseOrders: false,
        manageSalesOrders: true,
        manageInvoices: false,
        manageDeliveries: true,
        viewReports: false,
        manageUsers: false,
        manageSettings: false,
      },
      updatedAt: now,
    },
    viewer: {
      id: 'viewer',
      name: 'Viewer',
      permissions: {
        manageProducts: false,
        manageInventory: false,
        manageSuppliers: false,
        manageCustomers: false,
        managePurchaseOrders: false,
        manageSalesOrders: false,
        manageInvoices: false,
        manageDeliveries: false,
        viewReports: true,
        manageUsers: false,
        manageSettings: false,
      },
      updatedAt: now,
    },
  };
  for (const [id, data] of Object.entries(roles)) {
    batch.set(db.collection('roles').doc(id), data, { merge: true });
  }

  // 2. users (starter Admin placeholder — update doc ID to match Firebase Auth UID)
  batch.set(
    db.collection('users').doc('admin_seed_user'),
    {
      id: 'admin_seed_user',
      name: 'Eleanor Vance',
      email: 'eleanor.vance@hardware.supply',
      phone: '+1 (555) 100-0001',
      role: 'Admin',
      avatarUrl: '',
      isActive: true,
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 3. app_settings
  batch.set(
    db.collection('app_settings').doc('admin_seed_user'),
    {
      language: 'English (US)',
      currency: 'USD',
      orderNotifications: true,
      deliveryNotifications: true,
      inventoryAlerts: false,
      updatedAt: now,
    },
    { merge: true }
  );

  // 4. warehouses
  const warehouses = {
    'wh-main': {
      id: 'wh-main',
      name: 'Main Depot Warehouse (Zone A)',
      location: 'Bay 4, Logistics Boulevard',
      status: 'Operational',
      totalUnits: 1420,
      availableUnits: 1340,
      reservedUnits: 80,
      lowStockSkuCount: 14,
      aisles: [
        { name: 'Aisle 1 - Power Tools', itemCount: 320, capacityPercent: 92 },
        { name: 'Aisle 2 - Hand Tools & Fasteners', itemCount: 640, capacityPercent: 78 },
        { name: 'Aisle 3 - Plumbing & Electrical', itemCount: 460, capacityPercent: 84 },
      ],
      updatedAt: now,
    },
    'wh-north': {
      id: 'wh-north',
      name: 'North Distribution Center (Zone B)',
      location: '18 North Freight Corridor',
      status: 'Operational',
      totalUnits: 680,
      availableUnits: 650,
      reservedUnits: 30,
      lowStockSkuCount: 4,
      aisles: [
        { name: 'Aisle 1 - Heavy Machinery', itemCount: 280, capacityPercent: 74 },
        { name: 'Aisle 2 - Steel & Pipes', itemCount: 400, capacityPercent: 81 },
      ],
      updatedAt: now,
    },
    'wh-south': {
      id: 'wh-south',
      name: 'South Retail Store (Zone C)',
      location: '205 South Hardware Ave',
      status: 'Operational',
      totalUnits: 390,
      availableUnits: 375,
      reservedUnits: 15,
      lowStockSkuCount: 2,
      aisles: [
        { name: 'Aisle 1 - Retail Counter Stock', itemCount: 390, capacityPercent: 65 },
      ],
      updatedAt: now,
    },
  };
  for (const [id, data] of Object.entries(warehouses)) {
    batch.set(db.collection('warehouses').doc(id), data, { merge: true });
  }

  // 5. suppliers
  batch.set(
    db.collection('suppliers').doc('sup_001'),
    {
      id: 'sup_001',
      name: 'Global Hardware Solutions',
      nameLower: 'global hardware solutions',
      contactPerson: 'John Doe',
      phone: '+1 (555) 012-3456',
      email: 'contact@globalhw.com',
      website: 'www.globalhardware.com',
      gstNumber: '29AAAAA0000A1Z5',
      panNumber: 'ABCDE1234F',
      paymentTerms: 'Net 30',
      deliveryTime: '3-5 Days',
      preferredPayment: 'Bank Transfer',
      address: '123 Industrial Way, Logistics Park',
      city: 'Chicago',
      state: 'Illinois',
      pincode: '60601',
      isPreferred: true,
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 6. customers
  batch.set(
    db.collection('customers').doc('cust_001'),
    {
      id: 'cust_001',
      name: 'Global Hardware Supplies Ltd',
      nameLower: 'global hardware supplies ltd',
      phone: '+1 (555) 123-4567',
      email: 'contact@globalhw.com',
      gstNumber: '22AAAAA0000A1Z5',
      address: '123 Industrial Way, Suite 400',
      city: 'Chicago',
      state: 'Illinois',
      pincode: '60601',
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 7. products
  batch.set(
    db.collection('products').doc('prod_001'),
    {
      id: 'prod_001',
      name: 'Precision Drill Set',
      nameLower: 'precision drill set',
      category: 'Power Tools',
      brand: 'DeWalt',
      sku: 'DW-20V-MAX',
      purchasePrice: 110.0,
      sellingPrice: 189.0,
      stockQuantity: 42,
      minStockLevel: 10,
      unit: 'units',
      status: 'In Stock',
      supplierId: 'sup_001',
      supplierName: 'Global Hardware Solutions',
      description: '20V cordless precision drill set with carry case.',
      imageUrl: '',
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );
  batch.set(
    db.collection('products').doc('prod_002'),
    {
      id: 'prod_002',
      name: 'Concrete Anchor Bolts',
      nameLower: 'concrete anchor bolts',
      category: 'Fasteners',
      brand: 'Hilti',
      sku: 'CAB-M12-120',
      purchasePrice: 18.0,
      sellingPrice: 32.0,
      stockQuantity: 45,
      minStockLevel: 150,
      unit: 'units',
      status: 'Low Stock',
      supplierId: 'sup_001',
      supplierName: 'Global Hardware Solutions',
      description: 'M12 x 120mm galvanized concrete anchor bolts.',
      imageUrl: '',
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 8. inventory
  batch.set(
    db.collection('inventory').doc('prod_001_wh-main'),
    {
      id: 'prod_001_wh-main',
      productId: 'prod_001',
      productName: 'Precision Drill Set',
      subtitle: 'DeWalt 20V Max Series',
      sku: 'DW-20V-MAX',
      warehouseId: 'wh-main',
      warehouseName: 'Main Depot Warehouse (Zone A)',
      availableQty: 42,
      reservedQty: 0,
      minimumQty: 10,
      unit: 'Units',
      status: 'IN STOCK',
      updatedAt: now,
    },
    { merge: true }
  );
  batch.set(
    db.collection('inventory').doc('prod_002_wh-main'),
    {
      id: 'prod_002_wh-main',
      productId: 'prod_002',
      productName: 'Concrete Anchor Bolts',
      subtitle: 'M12 x 120mm Galvanized',
      sku: 'CAB-M12-120',
      warehouseId: 'wh-main',
      warehouseName: 'Main Depot Warehouse (Zone A)',
      availableQty: 45,
      reservedQty: 0,
      minimumQty: 150,
      unit: 'Units',
      status: 'LOW STOCK',
      updatedAt: now,
    },
    { merge: true }
  );

  // 9. stock_adjustments
  batch.set(
    db.collection('stock_adjustments').doc('adj_001'),
    {
      id: 'adj_001',
      productId: 'prod_001',
      productName: 'Precision Drill Set',
      sku: 'DW-20V-MAX',
      warehouseId: 'wh-main',
      warehouseName: 'Main Depot Warehouse (Zone A)',
      adjustmentType: 'add',
      quantity: 42,
      previousQty: 0,
      newQty: 42,
      reason: 'Initial opening stock',
      adjustedByUserId: 'admin_seed_user',
      adjustedByName: 'Eleanor Vance',
      createdAt: now,
    },
    { merge: true }
  );

  // 10. sales_orders
  batch.set(
    db.collection('sales_orders').doc('so_2001'),
    {
      id: 'so_2001',
      orderNumber: '#SO-2001',
      customerId: 'cust_001',
      customerName: 'Global Hardware Supplies Ltd',
      deliveryAddress: '123 Industrial Way, Suite 400, Chicago, IL 60601',
      orderDate: now,
      deliveryDate: now,
      status: 'Pending',
      items: [
        {
          productId: 'prod_001',
          productName: 'Precision Drill Set',
          sku: 'DW-20V-MAX',
          quantity: 5,
          unitPrice: 189.0,
          lineTotal: 945.0,
        },
      ],
      subtotal: 945.0,
      taxRate: 0.08,
      taxAmount: 75.6,
      discountAmount: 0.0,
      grandTotal: 1020.6,
      invoiceId: 'inv_5001',
      notes: 'Deliver to loading dock B',
      createdBy: 'admin_seed_user',
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 11. purchase_orders
  batch.set(
    db.collection('purchase_orders').doc('po_1024'),
    {
      id: 'po_1024',
      poNumber: 'PO-2024-8991',
      supplierId: 'sup_001',
      supplierName: 'Global Hardware Solutions',
      issueDate: now,
      expectedDeliveryDate: now,
      status: 'Approved',
      paymentStatus: 'Partially Paid',
      items: [
        {
          productId: 'prod_001',
          productName: 'Precision Drill Set',
          sku: 'DW-20V-MAX',
          quantity: 20,
          unitPrice: 110.0,
          lineTotal: 2200.0,
        },
      ],
      subtotal: 2200.0,
      discountPercent: 5.0,
      discountAmount: 110.0,
      taxPercent: 8.5,
      taxAmount: 177.65,
      shippingCost: 250.0,
      grandTotal: 2517.65,
      notes: 'Standard freight shipment',
      isDraft: false,
      createdBy: 'admin_seed_user',
      createdAt: now,
      updatedAt: now,
    },
    { merge: true }
  );

  // 12. invoices
  batch.set(
    db.collection('invoices').doc('inv_5001'),
    {
      id: 'inv_5001',
      invoiceNumber: 'INV-2023-001',
      salesOrderId: 'so_2001',
      salesOrderNumber: '#SO-2001',
      customerId: 'cust_001',
      customerName: 'Global Hardware Supplies Ltd',
      customerPhone: '+1 (555) 123-4567',
      customerEmail: 'contact@globalhw.com',
      invoiceDate: now,
      dueDate: now,
      status: 'Unpaid',
      items: [
        {
          productId: 'prod_001',
          productName: 'Precision Drill Set',
          quantity: 5,
          unitPrice: 189.0,
          lineTotal: 945.0,
        },
      ],
      subtotal: 945.0,
      taxPercent: 8.0,
      taxAmount: 75.6,
      discountAmount: 0.0,
      grandTotal: 1020.6,
      paidAt: null,
      createdAt: now,
    },
    { merge: true }
  );

  // 13. notifications
  batch.set(
    db.collection('notifications').doc('notif_001'),
    {
      id: 'notif_001',
      type: 'low_stock',
      title: 'Low Stock Alert: Concrete Anchor Bolts',
      body: 'Only 45 units remaining (Minimum: 150)',
      targetRoute: '/inventory',
      targetId: 'prod_002',
      isRead: false,
      createdAt: now,
    },
    { merge: true }
  );

  // 14. dashboard_stats
  batch.set(
    db.collection('dashboard_stats').doc('global'),
    {
      purchaseOrderCount: 1,
      customerCount: 1,
      invoiceCount: 1,
      supplierCount: 1,
      grossRevenue: 1020.6,
      netMarginPercent: 28.4,
      salesSeries: [{ date: '2026-11-23', amount: 1020.6 }],
      updatedAt: now,
    },
    { merge: true }
  );

  await batch.commit();
  console.log('Successfully seeded all 14 Firestore collections in stockforgeeee!');
}

seedAll().catch((err) => {
  console.error('Failed to seed Firestore:', err);
  process.exit(1);
});
