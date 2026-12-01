# StockForge — Remaining Files & Incomplete Implementations Audit

> **Audited Workspace:** `d:\flutter_projects\new`  
> **Test Status Verified:** `flutter test --no-pub` -> **29/29 tests passing** (`test/unit/` & `test/widget/`).  
> **Firebase Status:** Connected to project `stockforgeeee` (`lib/firebase_options.dart`, `firestore.rules`, `firestore.indexes.json` deployed; live database seeding via `tool/seed_firestore.mjs` still requires `serviceAccountKey.json`).

---

## 1. What Has Already Been Completed

- **Core Services & State Wiring (`lib/`):**
  - `lib/app/app.dart` (`MultiProvider` with `AppSession` & `FirestoreService`)
  - `lib/app/app_session.dart`
  - `lib/core/services/firestore_service.dart` (CRUD + `adjustStock` transaction)
  - `lib/core/services/storage_service.dart` (`PersistentStorageService` via `shared_preferences`, `SecureStorageService` via `flutter_secure_storage`)
  - `lib/core/services/export_service.dart` (`exportCsv` & `exportPdf`)
  - `lib/core/services/firebase_seed_service.dart` + `tool/seed_firestore.mjs`
- **Firebase Auth & Persistence Wiring:**
  - `SplashPage` checks `FirebaseAuth.instance.currentUser`
  - `LoginPage` uses `AuthRepositoryImpl` + `PersistentStorageService` (`remembered_email`)
  - `ForgotPasswordPage` & `ResetPasswordPage` integrate `FirebaseAuth`
  - `SettingsPage` persists language, currency (`USD`), and notification toggles via `PersistentStorageService`
- **Partial Firestore Write Wiring:**
  - `AddProductPage`, `AddCustomerPage`, `AddSupplierPage` (supports edit via `RouteNames.editSupplier`), `CreateOrderPage`, `StockAdjustmentPage`, `ProductSelector`, `WarehouseSelector`, `RolesPermissionsPage` (save), `InvoiceDetailsPage` (mark paid + PDF export), `ReportDetailsPage` (CSV export)
- **Fixed Bugs & Docs:**
  - `ProductDetailsPage` rebuilt for Product Details (no longer shows Purchase Order UI) and accepts `product` argument
  - `ReportsPage` routes updated to `RouteNames.reportDetails`, `RouteNames.suppliers`, `RouteNames.customers`, `RouteNames.invoices`, and search filtering added
  - `README.md` merge conflict resolved; `SRS_DOCUMENT.md` & `WIDGETS_GUIDE.md` added

---

## 2. Remaining Missing Files to Create

### 2.1 Domain & Data Layers (Missing in 9 of 10 Feature Modules)
Only `lib/features/auth/` has `domain/` and `data/` layers. All other modules write raw `Map<String, dynamic>` directly or rely on hardcoded UI maps.

| Module | Remaining Files to Create | Purpose |
| :--- | :--- | :--- |
| **Dashboard** | `lib/features/dashboard/domain/entities/dashboard_stats.dart`<br>`lib/features/dashboard/data/models/dashboard_stats_model.dart`<br>`lib/features/dashboard/domain/repositories/dashboard_repository.dart`<br>`lib/features/dashboard/data/repositories/dashboard_repository_impl.dart` | Typed KPI counts, low-stock alerts, sales chart series, recent orders |
| **Products** | `lib/features/products/domain/entities/product.dart`<br>`lib/features/products/data/models/product_model.dart`<br>`lib/features/products/domain/repositories/product_repository.dart`<br>`lib/features/products/data/repositories/product_repository_impl.dart` | Typed Product CRUD, SKU uniqueness check, category/status filters |
| **Customers** | `lib/features/customers/domain/entities/customer.dart`<br>`lib/features/customers/data/models/customer_model.dart`<br>`lib/features/customers/domain/repositories/customer_repository.dart`<br>`lib/features/customers/data/repositories/customer_repository_impl.dart` | Typed Customer CRUD + customer order/invoice queries |
| **Suppliers** | `lib/features/suppliers/domain/entities/supplier.dart`<br>`lib/features/suppliers/data/models/supplier_model.dart`<br>`lib/features/suppliers/domain/repositories/supplier_repository.dart`<br>`lib/features/suppliers/data/repositories/supplier_repository_impl.dart` | Typed Supplier CRUD, preferred status, supplied products |
| **Inventory** | `lib/features/inventory/domain/entities/inventory_item.dart`<br>`lib/features/inventory/domain/entities/warehouse.dart`<br>`lib/features/inventory/data/models/inventory_item_model.dart`<br>`lib/features/inventory/data/models/warehouse_model.dart`<br>`lib/features/inventory/domain/repositories/inventory_repository.dart`<br>`lib/features/inventory/data/repositories/inventory_repository_impl.dart` | Warehouse stock tracking, aisle distribution, low/out-of-stock queries |
| **Stock Adjustment** | `lib/features/stock_adjustment/domain/entities/stock_adjustment.dart`<br>`lib/features/stock_adjustment/data/models/stock_adjustment_model.dart`<br>`lib/features/stock_adjustment/domain/repositories/stock_adjustment_repository.dart`<br>`lib/features/stock_adjustment/data/repositories/stock_adjustment_repository_impl.dart` | Adjustment history & transactional stock updates |
| **Orders** | `lib/features/orders/domain/entities/sales_order.dart`<br>`lib/features/orders/domain/entities/purchase_order.dart`<br>`lib/features/orders/domain/entities/order_line_item.dart`<br>`lib/features/orders/data/models/sales_order_model.dart`<br>`lib/features/orders/data/models/purchase_order_model.dart`<br>`lib/features/orders/domain/repositories/order_repository.dart`<br>`lib/features/orders/data/repositories/order_repository_impl.dart` | Sales Orders & Purchase Orders CRUD, drafts, status workflows |
| **Reports & Invoices** | `lib/features/reports/domain/entities/invoice.dart`<br>`lib/features/reports/domain/entities/report_summary.dart`<br>`lib/features/reports/data/models/invoice_model.dart`<br>`lib/features/reports/domain/repositories/report_repository.dart`<br>`lib/features/reports/data/repositories/report_repository_impl.dart` | Invoice CRUD, payment status updates, aggregated report queries |
| **Profile & RBAC** | `lib/features/profile/domain/entities/role_permission.dart`<br>`lib/features/profile/domain/entities/app_settings.dart`<br>`lib/features/profile/data/models/role_permission_model.dart`<br>`lib/features/profile/domain/repositories/profile_repository.dart`<br>`lib/features/profile/data/repositories/profile_repository_impl.dart` | User management, role permission loading, profile/settings sync |

---

### 2.2 Missing UI Pages & Core Services
- [ ] `lib/features/suppliers/presentation/pages/edit_supplier_page.dart` — Dedicated Edit Supplier screen (currently `RouteNames.editSupplier` reuses `AddSupplierPage`).
- [ ] `lib/features/orders/presentation/pages/create_sales_order_page.dart` — Create Sales Order form (currently `CreateOrderPage` only creates Purchase Orders).
- [ ] `lib/features/notifications/presentation/pages/notifications_page.dart` — Low-stock & order alerts screen for the notification bell buttons on `DashboardPage` and `InventoryPage`.
- [ ] `lib/features/profile/presentation/pages/legal_document_page.dart` — Privacy Policy & Terms & Conditions view for `SettingsPage`.
- [ ] `lib/core/services/rbac_service.dart` — Role & permission provider reading `roles/{role}` from Firestore to guard routes/buttons (`UsersPage`, `RolesPermissionsPage`, delete buttons, stock adjustments).
- [ ] `lib/core/services/currency_service.dart` *(or extend `Formatters`)* — Apply selected currency (`USD`, `INR`, `EUR`, `GBP`) consistently across the app instead of mixed hardcoded `\$` and `₹`.

---

### 2.3 Missing Asset Files
Declared in `lib/core/constants/asset_constants.dart` and `pubspec.yaml`, but missing on disk (folders currently contain only `.gitkeep`):
- [ ] `assets/images/placeholders/placeholder.png` (referenced in `SupplierDetailsPage` line 601)
- [ ] `assets/images/onboarding/onboarding1.png` (referenced in `AssetConstants.onboarding1`)
- [ ] `assets/images/products/*` (product thumbnail images or remove unused folder declaration)
- [ ] `assets/icons/common/*`, `navigation/*`, `orders/*`, `products/*`, `reports/*` (SVG icons or remove unused folder declarations from `pubspec.yaml`)

---

### 2.4 Missing Firebase Key (for Live DB Seeding)
- [ ] `serviceAccountKey.json` *(gitignored)* — Required to run `node tool/seed_firestore.mjs` and populate all 14 Firestore collections in project `stockforgeeee`.

---

### 2.5 Missing / Remaining Test Files
Currently `test/` only has `email_service_test.dart`, `user_test.dart`, and 5 static widget test files (`dashboard_page_test.dart`, `figma_screens_test.dart`, `login_page_test.dart`, `otp_verification_page_test.dart`, `splash_page_test.dart`):
- [ ] `test/unit/validators_test.dart` & `test/unit/formatters_test.dart`
- [ ] `test/unit/firestore_service_test.dart` & `test/unit/export_service_test.dart`
- [ ] `test/unit/storage_service_test.dart` & `test/unit/app_session_test.dart`
- [ ] `test/unit/repositories/*_test.dart` (unit tests for all feature repositories/models)
- [ ] `test/widget/crud_flows_test.dart` (form validation, search/filter, delete confirmation tests)
- [ ] Expand `integration_test/app_test.dart` (currently only checks `SplashPage`) to test end-to-end Login -> Dashboard -> CRUD -> Stock Adjustment -> Reports -> Logout.

---

## 3. Existing Files That Still Need Completion / Fixes

### 3.1 Existing Pages Still Using Hardcoded Mock Data (Not Reading from Firestore Yet)
Even though `FirestoreService` exists, **no list or detail page currently reads from Firestore** (only `ProductSelector` and `WarehouseSelector` stream from Firestore):
- [ ] `lib/features/dashboard/presentation/pages/dashboard_page.dart` — Hardcoded `'Khush Dobariya'`, KPIs, low-stock alerts, static `_SalesChartPainter`, recent orders; empty bell `onPressed: () {}` (line 160).
- [ ] `lib/features/products/presentation/pages/products_page.dart` — Hardcoded `_products`; `_searchController` does not filter `_products`; AppBar search (line 115) & Filter (line 193) are `() {}`; Edit button does not pass `product` argument (line 382).
- [ ] `lib/features/products/presentation/pages/edit_product_page.dart` — Does not accept `product` route argument and does not call `FirestoreService.update()`.
- [ ] `lib/features/products/presentation/pages/product_details_page.dart` — Needs live Edit/Delete Firestore actions and dynamic fields beyond fallback defaults.
- [ ] `lib/features/customers/presentation/pages/customers_page.dart` — Hardcoded `_customers`; AppBar search `onPressed: () {}` (line 108).
- [ ] `lib/features/customers/presentation/pages/edit_customer_page.dart` — `_handleUpdate()` only shows `SnackBar` and pops; does not call `FirestoreService.update()`.
- [ ] `lib/features/customers/presentation/pages/customer_details_page.dart` — Hardcoded customer/orders/invoices; does not accept `customer` argument; Delete only shows `SnackBar`.
- [ ] `lib/features/suppliers/presentation/pages/suppliers_page.dart` — Hardcoded `_suppliers`; AppBar search `onPressed: () {}` (line 124).
- [ ] `lib/features/suppliers/presentation/pages/supplier_details_page.dart` — Hardcoded supplier data; does not accept `supplier` argument; overflow `more_vert` is `() {}` (line 83).
- [ ] `lib/features/inventory/presentation/pages/inventory_page.dart` — Hardcoded `_inventoryItems`; `_searchController` does not filter; bell `onPressed: () {}` (line 121).
- [ ] `lib/features/inventory/presentation/pages/stock_details_page.dart` — Hardcoded warehouse/aisle stats; does not accept `warehouse` argument.
- [ ] `lib/features/orders/presentation/pages/orders_page.dart` — Hardcoded `_salesOrders`; `_searchController` does not filter; AppBar search (line 111) & Filter (line 189) are `() {}`.
- [ ] `lib/features/orders/presentation/pages/purchase_orders_page.dart` — Hardcoded `_purchaseOrders`; `_searchController` does not filter; AppBar search (line 111) & Filter (line 192) are `() {}`.
- [ ] `lib/features/orders/presentation/pages/order_details_page.dart` — Hardcoded line items/totals; Save Changes / Save Draft only show `SnackBar`; `more_vert` is `() {}` (line 75).
- [ ] `lib/features/orders/presentation/pages/sales_order_details_page.dart` — Hardcoded order details; Delete only shows `SnackBar`; status actions need Firestore wiring.
- [ ] `lib/features/reports/presentation/pages/reports_page.dart` — AppBar search icon is `() {}` (line 131).
- [ ] `lib/features/reports/presentation/pages/report_details_page.dart` — Hardcoded revenue metrics, `ReportTable`, and CSV export rows; does not accept `reportType` argument passed by `ReportsPage`.
- [ ] `lib/features/reports/presentation/pages/invoices_page.dart` — Hardcoded `_invoices`; AppBar search (line 120) & row button (line 180) are `() {}`.
- [ ] `lib/features/reports/presentation/pages/invoice_details_page.dart` — Hardcoded invoice details & PDF rows; AppBar search is `() {}` (line 65); `"Mark as Paid"` updates hardcoded doc `'INV-2023-001'` field `'paymentStatus'` instead of dynamic doc ID and schema field `'status'`.
- [ ] `lib/features/profile/presentation/pages/profile_page.dart` — Loads static name/email; `"Save Changes"` only shows `SnackBar`; `"Change Password"` is `() {}` (line 268).
- [ ] `lib/features/profile/presentation/pages/users_page.dart` — Hardcoded `_allUsers` with `+91 0000000000`; AppBar search is `() {}` (line 197); Add/Edit/Delete not saved to Firestore.
- [ ] `lib/features/profile/presentation/pages/roles_permissions_page.dart` — Loads hardcoded `_permissions` instead of fetching from `roles/{role}`; AppBar icon is `() {}` (line 113).
- [ ] `lib/features/profile/presentation/pages/settings_page.dart` — `"Privacy Policy"` & `"Terms & Conditions"` are `() {}` (line 434); Logout does not call `FirebaseAuth.instance.signOut()` or `AppSession.signOut()`.

### 3.2 Schema Field Alignment Fixes Needed
- [ ] `lib/features/orders/presentation/pages/create_order_page.dart` — Writes `lineItems`, `expectedDelivery`, `discount`, `tax` instead of `items`, `expectedDeliveryDate`, `discountAmount`, `taxAmount` defined in `FIREBASE_DATABASE_SCHEMA.md` & `tool/seed_firestore.mjs`.
- [ ] `lib/core/services/firestore_service.dart` (`adjustStock`) — Writes `previousProductStock`/`newProductStock`/`performedBy` vs `previousQty`/`newQty`/`adjustedByUserId` in `FIREBASE_DATABASE_SCHEMA.md`.
- [ ] `lib/features/reports/presentation/pages/invoice_details_page.dart` — Uses doc ID `'INV-2023-001'` and `'paymentStatus': 'Paid'` instead of dynamic invoice ID and `'status': 'Paid'`.

### 3.3 Platform & Release Configuration Files
- [ ] `android/app/build.gradle.kts` — Replace `com.example.hardware_management_system` `applicationId`/`namespace` and debug `signingConfig` on `release` builds.
- [ ] `ios/Runner/Info.plist` & `ios/Runner.xcodeproj/project.pbxproj` — Update `CFBundleDisplayName` to `StockForge` and production bundle ID.
- [ ] Native launcher icons & splash screen assets for Android, iOS, and Windows.
- [ ] Clean up unused legacy widgets (e.g., `lib/features/dashboard/presentation/widgets/recent_orders.dart` with `mockOrders`, unused `ProductCard`, `OrderCard`, etc.) if pages keep inline card layouts.
