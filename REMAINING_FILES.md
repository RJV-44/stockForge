# StockForge — Remaining Files & Incomplete Implementations

> **Workspace:** `d:\flutter_projects\new`  
> **Scope:** Lists only the **remaining** missing items and **incomplete existing files** needed for full completion.

---

## 1. Remaining External / Optional Files

### 1.1 Remaining Asset Artwork (Optional Custom Icons / Product Photos)
Folders declared in `pubspec.yaml` that still contain only `.gitkeep` (app currently uses Material `Icons` where custom SVGs/photos are absent):
- [ ] `assets/images/products/*` *(optional product thumbnail images, or remove unused declaration in `pubspec.yaml`)*
- [ ] `assets/icons/common/*`, `navigation/*`, `orders/*`, `products/*`, `reports/*` *(optional SVG icons, or remove unused declarations in `pubspec.yaml`)*

### 1.2 Missing Firebase Key (for Live DB Seeding)
- [ ] `serviceAccountKey.json` *(gitignored, download from Firebase Console -> Project Settings -> Service accounts)* — Required to run `node tool/seed_firestore.mjs` and populate all 14 Firestore collections in project `stockforgeeee`.

### 1.3 Remaining Repository Mock & Firestore-Wired Tests
- [ ] `test/unit/repositories/*_test.dart` — Mocked Firestore unit tests for `DashboardRepositoryImpl`, `ProductRepositoryImpl`, `CustomerRepositoryImpl`, `SupplierRepositoryImpl`, `InventoryRepositoryImpl`, `StockAdjustmentRepositoryImpl`, `OrderRepositoryImpl`, `ReportRepositoryImpl`, `ProfileRepositoryImpl`.
- [ ] `test/widget/crud_flows_test.dart` — Search/filter, delete confirmation, and Firestore-backed widget tests once Section 2 UI wiring is complete.

---

## 2. Existing Files That Still Need Completion / Fixes

### 2.1 Existing Pages Still Using Hardcoded Mock Data (Not Reading from Firestore Yet)
Even though repositories and `FirestoreService` exist, **list & detail pages still display hardcoded lists** (only `ProductSelector`, `WarehouseSelector`, and `NotificationsPage` stream from Firestore):
- [ ] `lib/features/dashboard/presentation/pages/dashboard_page.dart` — Hardcoded `'Khush Dobariya'`, KPIs, low-stock alerts, static `_SalesChartPainter`, recent orders; empty bell `onPressed: () {}` (line 160).
- [ ] `lib/features/products/presentation/pages/products_page.dart` — Hardcoded `_products`; `_searchController` does not filter `_products`; AppBar search (line 115) & Filter (line 193) are `() {}`; Edit button does not pass `product` argument (line 382).
- [ ] `lib/features/products/presentation/pages/edit_product_page.dart` — Does not accept `product` route argument and does not call `ProductRepository` / `FirestoreService.update()`.
- [ ] `lib/features/products/presentation/pages/product_details_page.dart` — Needs live Edit/Delete Firestore actions and dynamic fields beyond fallback defaults.
- [ ] `lib/features/customers/presentation/pages/customers_page.dart` — Hardcoded `_customers`; AppBar search `onPressed: () {}` (line 108).
- [ ] `lib/features/customers/presentation/pages/edit_customer_page.dart` — `_handleUpdate()` only shows `SnackBar` and pops; does not call `CustomerRepository` / `FirestoreService.update()`.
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
- [ ] `lib/features/profile/presentation/pages/settings_page.dart` — `"Privacy Policy"` & `"Terms & Conditions"` are `() {}` (line 434); Logout does not call `AppSession.signOut()` or `FirebaseAuth.instance.signOut()`, and currency dropdown does not update `CurrencyService`.

### 2.2 Schema Field Alignment Fixes Needed
- [ ] `lib/features/orders/presentation/pages/create_order_page.dart` — Writes `lineItems`, `expectedDelivery`, `discount`, `tax` instead of `items`, `expectedDeliveryDate`, `discountAmount`, `taxAmount` defined in `FIREBASE_DATABASE_SCHEMA.md` & `tool/seed_firestore.mjs`.
- [ ] `lib/core/services/firestore_service.dart` (`adjustStock`) — Writes `previousProductStock`/`newProductStock`/`performedBy` vs `previousQty`/`newQty`/`adjustedByUserId` in `FIREBASE_DATABASE_SCHEMA.md`.
- [ ] `lib/features/reports/presentation/pages/invoice_details_page.dart` — Uses doc ID `'INV-2023-001'` and `'paymentStatus': 'Paid'` instead of dynamic invoice ID and `'status': 'Paid'`.

### 2.3 Platform & Release Configuration Files
- [ ] `android/app/build.gradle.kts` — Replace `com.example.hardware_management_system` `applicationId`/`namespace` and debug `signingConfig` on `release` builds.
- [ ] `ios/Runner/Info.plist`, `ios/Runner/GoogleServiceInfo.plist`, & `ios/Runner.xcodeproj/project.pbxproj` — Update `CFBundleDisplayName` to `StockForge`, add iOS Firebase plist on macOS, and set production bundle ID.
- [ ] Native launcher icons & splash screen assets for Android, iOS, and Windows.
- [ ] Clean up unused legacy widgets (e.g., `lib/features/dashboard/presentation/widgets/recent_orders.dart` with `mockOrders`, unused `ProductCard`, `OrderCard`, etc.) if pages keep inline card layouts.
