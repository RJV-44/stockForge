# StockForge — Firebase Cloud Firestore Database Schema & Setup Guide

This document defines every **Firebase Cloud Firestore collection ("table")**, **document field**, **data type**, **relationship**, **index**, and **security rule** needed to power all **33 screens** of the **StockForge** Hardware Management System (`d:\flutter_projects\new`).

> **SQL vs. Firebase Terminology:**  
> In Cloud Firestore, **Collections** act like SQL **Tables**, **Documents** act like **Rows**, and **Fields** act like **Columns**.

---

## 1. Quick Collection Overview (All "Tables")

| # | Collection Name | Purpose | Mapped UI Screens |
| :--- | :--- | :--- | :--- |
| 1 | `users` | Team accounts, profile info, role assignment | `LoginPage`, `ProfilePage`, `UsersPage` |
| 2 | `roles` | RBAC permission matrix per role | `RolesPermissionsPage` |
| 3 | `app_settings` | Per-user / app preferences (currency, language, alerts) | `SettingsPage` |
| 4 | `products` | Product catalog, SKUs, pricing, stock summary | `ProductsPage`, `AddProductPage`, `EditProductPage`, `ProductDetailsPage` |
| 5 | `customers` | Customer directory, GST, billing/shipping address | `CustomersPage`, `AddCustomerPage`, `EditCustomerPage`, `CustomerDetailsPage` |
| 6 | `suppliers` | Supplier directory, contact, GST/PAN, payment terms | `SuppliersPage`, `AddSupplierPage`, `SupplierDetailsPage` |
| 7 | `warehouses` | Warehouse locations, operational status, aisles | `StockDetailsPage`, `WarehouseSelector` |
| 8 | `inventory` | Stock levels per product per warehouse | `InventoryPage`, `StockDetailsPage`, `DashboardPage` |
| 9 | `stock_adjustments` | Immutable audit log of stock in/out/damaged/audit | `StockAdjustmentPage` |
| 10 | `sales_orders` | Customer sales orders + line items | `OrdersPage`, `SalesOrderDetailsPage`, `DashboardPage` |
| 11 | `purchase_orders` | Supplier purchase orders, drafts, line items & totals | `PurchaseOrdersPage`, `CreateOrderPage`, `OrderDetailsPage` |
| 12 | `invoices` | Customer invoices & payment status | `InvoicesPage`, `InvoiceDetailsPage`, `CustomerDetailsPage` |
| 13 | `notifications` | Low-stock & order/delivery alerts | `DashboardPage`, `InventoryPage` (bell icon) |
| 14 | `dashboard_stats` | Pre-aggregated counts & daily sales totals (1 doc: `summary`) | `DashboardPage`, `ReportsPage`, `ReportDetailsPage` |

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    ROLES ||--o{ USERS : "assigned to"
    USERS ||--o| APP_SETTINGS : "has preferences"
    SUPPLIERS ||--o{ PRODUCTS : "supplies"
    SUPPLIERS ||--o{ PURCHASE_ORDERS : "receives"
    PRODUCTS ||--o{ INVENTORY : "tracked in"
    WAREHOUSES ||--o{ INVENTORY : "stores"
    PRODUCTS ||--o{ STOCK_ADJUSTMENTS : "adjusted by"
    WAREHOUSES ||--o{ STOCK_ADJUSTMENTS : "occurs at"
    CUSTOMERS ||--o{ SALES_ORDERS : "places"
    SALES_ORDERS ||--o| INVOICES : "billed by"
    CUSTOMERS ||--o{ INVOICES : "billed to"
```

---

## 3. Detailed Collection ("Table") Definitions

### 3.1 `users`
- **Document ID:** Firebase Auth `uid` (e.g., `uid_abc123`)
- **Screens:** `LoginPage`, `ProfilePage`, `UsersPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Matches Firebase Auth `uid` |
| `name` | `string` | Yes | `"Eleanor Vance"` |
| `email` | `string` | Yes | `"eleanor.vance@hardware.supply"` |
| `phone` | `string` | No | `"+1 (555) 123-4567"` |
| `role` | `string` | Yes | `"Admin"` \| `"Manager"` \| `"Staff"` \| `"Viewer"` |
| `avatarUrl` | `string` | No | Firebase Storage URL or `""` |
| `isActive` | `boolean` | Yes | `true` |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.2 `roles`
- **Document ID:** Role slug (`admin`, `manager`, `staff`, `viewer`)
- **Screens:** `RolesPermissionsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | `"admin"` |
| `name` | `string` | Yes | `"Admin"` |
| `permissions` | `map<string, boolean>` | Yes | Keys matching the 11 toggles in `RolesPermissionsPage` (see below) |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

**`permissions` map keys:**
```json
{
  "manageProducts": true,
  "manageInventory": true,
  "manageSuppliers": true,
  "manageCustomers": true,
  "managePurchaseOrders": true,
  "manageSalesOrders": true,
  "manageInvoices": true,
  "manageDeliveries": true,
  "viewReports": true,
  "manageUsers": true,
  "manageSettings": true
}
```

---

### 3.3 `app_settings`
- **Document ID:** User `uid` (same as `users` doc ID)
- **Screens:** `SettingsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `language` | `string` | Yes | `"English (US)"` \| `"Spanish"` \| `"French"` \| `"German"` |
| `currency` | `string` | Yes | `"USD"` \| `"INR"` \| `"EUR"` \| `"GBP"` |
| `orderNotifications` | `boolean` | Yes | `true` |
| `deliveryNotifications` | `boolean` | Yes | `true` |
| `inventoryAlerts` | `boolean` | Yes | `false` |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.4 `products`
- **Document ID:** Auto-generated ID (e.g., `prod_001`)
- **Screens:** `ProductsPage`, `AddProductPage`, `EditProductPage`, `ProductDetailsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `name` | `string` | Yes | `"Precision Drill Set"` |
| `nameLower` | `string` | Yes | `"precision drill set"` (for prefix/case-insensitive search) |
| `category` | `string` | Yes | `"Power Tools"` \| `"Hand Tools"` \| `"Fasteners"` \| `"Storage"` \| `"Machinery"` \| `"Plumbing & Pipes"` \| `"Electrical & Lighting"` \| `"Safety & PPE"` \| `"Building Materials"` |
| `brand` | `string` | Yes | `"DeWalt"` |
| `sku` | `string` | Yes | `"DW-20V-MAX"` (keep unique) |
| `purchasePrice` | `number` | Yes | `110.00` |
| `sellingPrice` | `number` | Yes | `149.99` |
| `stockQuantity` | `number` | Yes | `42` (total across warehouses) |
| `minStockLevel` | `number` | Yes | `10` (used to derive `Low Stock` status) |
| `unit` | `string` | Yes | `"units"` \| `"pcs"` \| `"coils"` |
| `status` | `string` | Yes | `"In Stock"` \| `"Low Stock"` \| `"Out of Stock"` |
| `supplierId` | `string` | Yes | Reference ID in `suppliers` |
| `supplierName` | `string` | Yes | Denormalized name for fast list rendering |
| `description` | `string` | No | `"20V brushless cordless hammer drill..."` |
| `imageUrl` | `string` | No | Firebase Storage URL |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.5 `customers`
- **Document ID:** Auto-generated ID (e.g., `cust_001`)
- **Screens:** `CustomersPage`, `AddCustomerPage`, `EditCustomerPage`, `CustomerDetailsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `name` | `string` | Yes | `"Global Hardware Supplies Ltd"` |
| `nameLower` | `string` | Yes | `"global hardware supplies ltd"` |
| `phone` | `string` | Yes | `"+1 (555) 123-4567"` |
| `email` | `string` | Yes | `"contact@globalhw.com"` |
| `gstNumber` | `string` | No | `"22AAAAA0000A1Z5"` |
| `address` | `string` | Yes | `"123 Industrial Way, Suite 400"` |
| `city` | `string` | Yes | `"Chicago"` |
| `state` | `string` | Yes | `"Illinois"` |
| `pincode` | `string` | Yes | `"60601"` |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.6 `suppliers`
- **Document ID:** Auto-generated ID (e.g., `sup_001`)
- **Screens:** `SuppliersPage`, `AddSupplierPage`, `SupplierDetailsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `name` | `string` | Yes | `"Global Hardware Solutions"` |
| `nameLower` | `string` | Yes | `"global hardware solutions"` |
| `contactPerson` | `string` | Yes | `"John Doe"` |
| `phone` | `string` | Yes | `"+1 (555) 012-3456"` |
| `email` | `string` | Yes | `"john@globalhardware.com"` |
| `website` | `string` | No | `"www.globalhardware.com"` |
| `gstNumber` | `string` | No | `"29AAAAA0000A1Z5"` |
| `panNumber` | `string` | No | `"ABCDE1234F"` |
| `paymentTerms` | `string` | No | `"Net 30"` |
| `deliveryTime` | `string` | No | `"3-5 Days"` |
| `preferredPayment` | `string` | No | `"Bank Transfer"` |
| `address` | `string` | Yes | `"123 Industrial Way, Logistics Park"` |
| `city` | `string` | Yes | `"Chicago"` |
| `state` | `string` | Yes | `"Illinois"` |
| `pincode` | `string` | Yes | `"60601"` |
| `isPreferred` | `boolean` | Yes | `true` |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.7 `warehouses`
- **Document ID:** Warehouse code (e.g., `wh-main`, `wh-north`, `wh-south`)
- **Screens:** `StockDetailsPage`, `WarehouseSelector`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | `"wh-main"` |
| `name` | `string` | Yes | `"Main Depot Warehouse (Zone A)"` |
| `location` | `string` | Yes | `"Bay 4, Logistics Boulevard"` |
| `status` | `string` | Yes | `"Operational"` \| `"Maintenance"` |
| `totalUnits` | `number` | Yes | `1420` |
| `availableUnits` | `number` | Yes | `1340` |
| `reservedUnits` | `number` | Yes | `80` |
| `lowStockSkuCount` | `number` | Yes | `14` |
| `aisles` | `array<map>` | No | `[{ "name": "Aisle 1 - Power Tools", "itemCount": 320, "capacityPercent": 92 }]` |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.8 `inventory`
- **Document ID:** `{productId}_{warehouseId}` (composite key prevents duplicate rows)
- **Screens:** `InventoryPage`, `StockDetailsPage`, `DashboardPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | `"prod_001_wh-main"` |
| `productId` | `string` | Yes | Reference to `products` |
| `productName` | `string` | Yes | `"Industrial Steel Beam"` |
| `subtitle` | `string` | No | `"H-Beam S-200 Series"` |
| `sku` | `string` | Yes | `"STL-H200"` |
| `warehouseId` | `string` | Yes | `"wh-main"` |
| `warehouseName` | `string` | Yes | `"Main Depot Warehouse (Zone A)"` |
| `availableQty` | `number` | Yes | `1240` |
| `reservedQty` | `number` | Yes | `0` |
| `minimumQty` | `number` | Yes | `300` |
| `unit` | `string` | Yes | `"Units"` \| `"Coils"` |
| `status` | `string` | Yes | `"IN STOCK"` \| `"LOW STOCK"` \| `"OUT OF STOCK"` |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.9 `stock_adjustments`
- **Document ID:** Auto-generated ID
- **Screens:** `StockAdjustmentPage`
- **Note:** Always update `inventory.availableQty`, `products.stockQuantity`, and add a `stock_adjustments` doc inside a single **Firestore Transaction (`runTransaction`)** so quantities never go out of sync.

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `productId` | `string` | Yes | Reference to `products` |
| `productName` | `string` | Yes | `"DeWalt Cordless Drill 20V"` |
| `sku` | `string` | Yes | `"DW-20V"` |
| `warehouseId` | `string` | Yes | `"wh-main"` |
| `warehouseName` | `string` | Yes | `"Main Depot Warehouse (Zone A)"` |
| `adjustmentType` | `string` | Yes | `"add"` \| `"deduct"` \| `"damaged"` \| `"audit"` |
| `quantity` | `number` | Yes | `25` |
| `previousQty` | `number` | Yes | `10` |
| `newQty` | `number` | Yes | `35` |
| `reason` | `string` | Yes | `"Restock shipment #PO-1024"` |
| `adjustedByUserId` | `string` | Yes | Auth `uid` |
| `adjustedByName` | `string` | Yes | `"Eleanor Vance"` |
| `createdAt` | `timestamp` | Yes | Server timestamp |

---

### 3.10 `sales_orders`
- **Document ID:** Auto-generated ID (e.g., `so_2001`)
- **Screens:** `OrdersPage`, `SalesOrderDetailsPage`, `CustomerDetailsPage`, `DashboardPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `orderNumber` | `string` | Yes | `"#SO-2001"` |
| `customerId` | `string` | Yes | Reference to `customers` |
| `customerName` | `string` | Yes | `"Acme Construction Co."` |
| `deliveryAddress` | `string` | Yes | `"742 Industrial Park, Chicago, IL"` |
| `orderDate` | `timestamp` | Yes | Order date |
| `deliveryDate` | `timestamp` | No | Expected/actual delivery date |
| `status` | `string` | Yes | `"Pending"` \| `"Confirmed"` \| `"Processing"` \| `"Delivered"` \| `"Completed"` \| `"Cancelled"` |
| `items` | `array<map>` | Yes | `[{ "productId": "prod_001", "productName": "...", "sku": "...", "quantity": 10, "unitPrice": 125.00, "lineTotal": 1250.00 }]` |
| `subtotal` | `number` | Yes | `1250.00` |
| `taxRate` | `number` | Yes | `0.08` |
| `taxAmount` | `number` | Yes | `100.00` |
| `discountAmount` | `number` | Yes | `0.00` |
| `grandTotal` | `number` | Yes | `1350.00` |
| `invoiceId` | `string` | No | Linked invoice doc ID |
| `notes` | `string` | No | Optional notes |
| `createdBy` | `string` | Yes | Auth `uid` |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.11 `purchase_orders`
- **Document ID:** Auto-generated ID (e.g., `po_1024`)
- **Screens:** `PurchaseOrdersPage`, `CreateOrderPage`, `OrderDetailsPage`, `SupplierDetailsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `poNumber` | `string` | Yes | `"PO-2024-8991"` |
| `supplierId` | `string` | Yes | Reference to `suppliers` |
| `supplierName` | `string` | Yes | `"Acme Industrial Supply"` |
| `issueDate` | `timestamp` | Yes | Issue date |
| `expectedDeliveryDate` | `timestamp` | No | Expected delivery date |
| `status` | `string` | Yes | `"Draft"` \| `"Pending"` \| `"Approved"` \| `"Completed"` \| `"Cancelled"` |
| `paymentStatus` | `string` | Yes | `"Unpaid"` \| `"Partially Paid"` \| `"Paid"` |
| `items` | `array<map>` | Yes | `[{ "productId": "prod_001", "productName": "Industrial Steel Bearings (Model X)", "sku": "BRG-X-109", "quantity": 10, "unitPrice": 150.00, "lineTotal": 1500.00 }]` |
| `subtotal` | `number` | Yes | `2186.00` |
| `discountPercent` | `number` | Yes | `5.0` |
| `discountAmount` | `number` | Yes | `109.30` |
| `taxPercent` | `number` | Yes | `8.5` |
| `taxAmount` | `number` | Yes | `176.51` |
| `shippingCost` | `number` | Yes | `250.00` |
| `grandTotal` | `number` | Yes | `2503.21` |
| `notes` | `string` | No | Shipping instructions |
| `isDraft` | `boolean` | Yes | `false` |
| `createdBy` | `string` | Yes | Auth `uid` |
| `createdAt` | `timestamp` | Yes | Server timestamp |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

### 3.12 `invoices`
- **Document ID:** Auto-generated ID (e.g., `inv_5001`)
- **Screens:** `InvoicesPage`, `InvoiceDetailsPage`, `CustomerDetailsPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `invoiceNumber` | `string` | Yes | `"INV-2023-001"` |
| `salesOrderId` | `string` | Yes | Reference to `sales_orders` |
| `salesOrderNumber` | `string` | Yes | `"SO-8921"` |
| `customerId` | `string` | Yes | Reference to `customers` |
| `customerName` | `string` | Yes | `"Industrial Builds Ltd"` |
| `customerPhone` | `string` | No | `"+1 (555) 123-4567"` |
| `customerEmail` | `string` | No | `"procurement@industrialbuilds.com"` |
| `invoiceDate` | `timestamp` | Yes | Issued date |
| `dueDate` | `timestamp` | No | Payment due date |
| `status` | `string` | Yes | `"Paid"` \| `"Unpaid"` \| `"Pending"` \| `"Overdue"` |
| `items` | `array<map>` | Yes | `[{ "productId": "...", "productName": "Steel Rods (12mm)", "quantity": 100, "unitPrice": 10.00, "lineTotal": 1000.00 }]` |
| `subtotal` | `number` | Yes | `1700.00` |
| `taxPercent` | `number` | Yes | `8.0` |
| `taxAmount` | `number` | Yes | `136.00` |
| `discountAmount` | `number` | Yes | `0.00` |
| `grandTotal` | `number` | Yes | `1836.00` |
| `paidAt` | `timestamp` | No | Set when marked as paid |
| `createdAt` | `timestamp` | Yes | Server timestamp |

---

### 3.13 `notifications`
- **Document ID:** Auto-generated ID
- **Screens:** `DashboardPage`, `InventoryPage`

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID |
| `type` | `string` | Yes | `"low_stock"` \| `"order"` \| `"delivery"` |
| `title` | `string` | Yes | `"Low Stock Alert: Concrete Anchor Bolts"` |
| `body` | `string` | Yes | `"Only 45 units remaining (Min: 150)"` |
| `targetRoute` | `string` | No | `"/inventory"` |
| `targetId` | `string` | No | Related product/order ID |
| `isRead` | `boolean` | Yes | `false` |
| `createdAt` | `timestamp` | Yes | Server timestamp |

---

### 3.14 `dashboard_stats` (Aggregated Summary Collection)
- **Document ID:** `global` (`dashboard_stats/global`)
- **Screens:** `DashboardPage`, `ReportDetailsPage`
- **Why:** Avoids reading thousands of documents just to display 4 KPI counters and chart points. Update via Cloud Functions triggers or client transactions.

| Field | Type | Required | Example / Notes |
| :--- | :--- | :---: | :--- |
| `purchaseOrderCount` | `number` | Yes | `24` |
| `customerCount` | `number` | Yes | `1248` |
| `invoiceCount` | `number` | Yes | `356` |
| `supplierCount` | `number` | Yes | `86` |
| `grossRevenue` | `number` | Yes | `42850.00` |
| `netMarginPercent` | `number` | Yes | `28.4` |
| `salesSeries` | `array<map>` | Yes | `[{ "date": "2026-11-23", "amount": 5400.00 }]` |
| `updatedAt` | `timestamp` | Yes | Server timestamp |

---

## 4. Sample Document JSON (Copy-Paste into Firebase Console)

### `products/prod_001`
```json
{
  "id": "prod_001",
  "name": "Precision Drill Set",
  "nameLower": "precision drill set",
  "category": "Power Tools",
  "brand": "DeWalt",
  "sku": "DW-20V-MAX",
  "purchasePrice": 110.0,
  "sellingPrice": 189.0,
  "stockQuantity": 42,
  "minStockLevel": 10,
  "unit": "units",
  "status": "In Stock",
  "supplierId": "sup_001",
  "supplierName": "Global Hardware Solutions",
  "description": "20V Max cordless precision drill set with two batteries.",
  "imageUrl": ""
}
```

### `sales_orders/so_2001`
```json
{
  "id": "so_2001",
  "orderNumber": "#SO-2001",
  "customerId": "cust_001",
  "customerName": "Acme Construction",
  "deliveryAddress": "123 Industrial Way, Chicago, IL",
  "status": "Pending",
  "items": [
    {
      "productId": "prod_001",
      "productName": "Precision Drill Set",
      "sku": "DW-20V-MAX",
      "quantity": 5,
      "unitPrice": 189.0,
      "lineTotal": 945.0
    }
  ],
  "subtotal": 945.0,
  "taxRate": 0.08,
  "taxAmount": 75.6,
  "discountAmount": 0.0,
  "grandTotal": 1020.6,
  "notes": "Deliver to loading dock B",
  "createdBy": "uid_admin"
}
```

---

## 5. Required Firestore Composite Indexes

Create these composite indexes in **Firebase Console -> Firestore Database -> Indexes** (or via `firestore.indexes.json`):

| Collection | Fields Indexed | Order | Used For |
| :--- | :--- | :--- | :--- |
| `products` | `category` (ASC), `status` (ASC), `nameLower` (ASC) | ASC | Filter + sort products |
| `inventory` | `warehouseId` (ASC), `status` (ASC) | ASC | Warehouse low-stock alerts |
| `stock_adjustments` | `productId` (ASC), `createdAt` (DESC) | MIXED | Product stock history |
| `sales_orders` | `customerId` (ASC), `orderDate` (DESC) | MIXED | Customer Details -> Recent Orders |
| `sales_orders` | `status` (ASC), `orderDate` (DESC) | MIXED | Filter sales orders by status |
| `purchase_orders` | `supplierId` (ASC), `issueDate` (DESC) | MIXED | Supplier Details -> Recent POs |
| `purchase_orders` | `status` (ASC), `issueDate` (DESC) | MIXED | Filter POs by status |
| `invoices` | `customerId` (ASC), `invoiceDate` (DESC) | MIXED | Customer Details -> Recent Invoices |
| `invoices` | `status` (ASC), `invoiceDate` (DESC) | MIXED | Unpaid/Overdue invoices filter |

---

## 6. Recommended Firestore Security Rules (`firestore.rules`)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() {
      return request.auth != null;
    }

    function currentUserDoc() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data;
    }

    function isActiveUser() {
      return isSignedIn() && currentUserDoc().isActive == true;
    }

    function hasRole(allowedRoles) {
      return isActiveUser() && currentUserDoc().role in allowedRoles;
    }

    // Users & Roles
    match /users/{userId} {
      allow read: if isActiveUser();
      allow update: if isActiveUser() && (request.auth.uid == userId || hasRole(['Admin']));
      allow create, delete: if hasRole(['Admin']);
    }

    match /roles/{roleId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin']);
    }

    match /app_settings/{userId} {
      allow read, write: if isActiveUser() && request.auth.uid == userId;
    }

    // Core Business Collections
    match /products/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager', 'Staff']);
    }

    match /customers/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager', 'Staff']);
    }

    match /suppliers/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager']);
    }

    match /warehouses/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager']);
    }

    match /inventory/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager', 'Staff']);
    }

    match /stock_adjustments/{docId} {
      allow read: if isActiveUser();
      allow create: if hasRole(['Admin', 'Manager', 'Staff']);
      allow update, delete: if false; // Immutable audit log
    }

    match /sales_orders/{docId} {
      allow read: if isActiveUser();
      allow create, update: if hasRole(['Admin', 'Manager', 'Staff']);
      allow delete: if hasRole(['Admin', 'Manager']);
    }

    match /purchase_orders/{docId} {
      allow read: if isActiveUser();
      allow create, update: if hasRole(['Admin', 'Manager']);
      allow delete: if hasRole(['Admin']);
    }

    match /invoices/{docId} {
      allow read: if isActiveUser();
      allow create, update: if hasRole(['Admin', 'Manager']);
      allow delete: if hasRole(['Admin']);
    }

    match /notifications/{docId} {
      allow read, update: if isActiveUser();
      allow create, delete: if hasRole(['Admin', 'Manager']);
    }

    match /dashboard_stats/{docId} {
      allow read: if isActiveUser();
      allow write: if hasRole(['Admin', 'Manager', 'Staff']);
    }
  }
}
```

---

## 7. Step-by-Step Setup Checklist in Firebase + Flutter

- [x] **Create Firebase Project** (`stockforgeeee`) in [Firebase Console](https://console.firebase.google.com/) and enable:
  - [ ] **Authentication** -> Enable **Email/Password** sign-in (`https://console.firebase.google.com/project/stockforgeeee/authentication/providers`).
  - [x] **Cloud Firestore** -> `(default)` database created and [firestore.rules](file:///d:/flutter_projects/new/firestore.rules) deployed.
  - [ ] **Firebase Storage** *(optional)* -> Enable if uploading product images and user avatars.
- [x] **Register Apps & Generate `firebase_options.dart`** (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleServiceInfo.plist`).
- [x] **Add FlutterFire Dependencies** to `pubspec.yaml` (`firebase_core`, `cloud_firestore`, `firebase_auth`).
- [x] **Initialize Firebase in `lib/main.dart`**.
- [ ] **Seed Initial Data** (all 14 collections via `tool/seed_firestore.mjs`):
  - [ ] Download Service Account JSON from `https://console.firebase.google.com/project/stockforgeeee/settings/serviceaccounts/adminsdk` into `d:\flutter_projects\new\` and run `node tool/seed_firestore.mjs`.
  - [ ] Create your first Admin user in Firebase Auth (`Build -> Authentication -> Users`) and update/create the matching `users/{uid}` document (`role: "Admin"`, `isActive: true`).
- [x] **Create Composite Indexes** from Section 5 (`firestore.indexes.json` deployed to `stockforgeeee`).
