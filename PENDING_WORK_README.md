# StockForge — Pending Work README, Step-by-Step How-To Guide & Checklist

> **Project Root:** `d:\flutter_projects\new`  
> **Firebase Project:** `stockforgeeee`  
> **Current Verified Test Status:** `flutter test --no-pub` -> **29/29 tests passing**  
> **Related Docs:** [REMAINING_FILES.md](file:///d:/flutter_projects/new/REMAINING_FILES.md) | [FIREBASE_DATABASE_SCHEMA.md](file:///d:/flutter_projects/new/FIREBASE_DATABASE_SCHEMA.md) | [SRS_DOCUMENT.md](file:///d:/flutter_projects/new/SRS_DOCUMENT.md) | [WIDGET_TREES.md](file:///d:/flutter_projects/new/WIDGET_TREES.md)

---

## 1. Current Project Status (What Is Done vs. Pending)

### Master Progress Checklist

#### Infrastructure & Firebase Connection
- [x] Register Flutter platforms (`android`, `ios`, `web`, `windows`) in `stockforgeeee` (`lib/firebase_options.dart`)
- [x] Add `firebase_core`, `cloud_firestore`, `firebase_auth`, `provider`, `shared_preferences`, `flutter_secure_storage`, `pdf`, `printing`, `csv`, `share_plus` to `pubspec.yaml`
- [x] Initialize Firebase in `lib/main.dart` and provide `AppSession` + `FirestoreService` in `lib/app/app.dart`
- [x] Deploy `firestore.rules` and `firestore.indexes.json` to `stockforgeeee`
- [x] Create `PersistentStorageService`, `SecureStorageService`, `ExportService`, `FirestoreService`, and `FirebaseSeedService`
- [ ] Enable **Email/Password** in Firebase Auth and seed all 14 Firestore collections (`tool/seed_firestore.mjs`)
- [ ] Fix Firestore field-name mismatches in `CreateOrderPage`, `InvoiceDetailsPage`, and `FirestoreService.adjustStock`

#### Authentication & User Session
- [x] Check Firebase Auth session on `SplashPage`
- [x] Wire `LoginPage` to `AuthRepositoryImpl` + `PersistentStorageService` (`remembered_email`)
- [x] Wire `ForgotPasswordPage` & `ResetPasswordPage` to `FirebaseAuth`
- [x] Wire `ProfilePage` Logout to `FirebaseAuth.instance.signOut()`
- [ ] Wire `ProfilePage` `"Save Changes"` and `"Change Password"` to Firebase Auth + `users/{uid}`
- [ ] Fix `SettingsPage` Logout to also sign out of `AppSession` / `FirebaseAuth`
- [ ] Create your first Admin user in Firebase Auth + `users/{uid}` in Firestore

#### Business Features (Reads, Updates, Deletes, Search & Filters)
- [x] Rebuild `ProductDetailsPage` to show product UI and accept `product` argument
- [x] Fix `ReportsPage` route targets & search filtering
- [x] Wire `SettingsPage` persistence (`shared_preferences`)
- [x] Wire Firestore creates/writes on `AddProductPage`, `AddCustomerPage`, `AddSupplierPage`, `CreateOrderPage`, `StockAdjustmentPage`, `RolesPermissionsPage` (save), `InvoiceDetailsPage` (mark paid + PDF), `ReportDetailsPage` (CSV)
- [ ] Wire **Firestore Reads (`StreamBuilder`)** across all list & detail pages (currently 16+ pages still use hardcoded lists)
- [ ] Wire **Edit & Delete** actions (`EditProductPage`, `EditCustomerPage`, `EditSupplierPage`, `CustomerDetailsPage`, `SupplierDetailsPage`, `OrderDetailsPage`, `SalesOrderDetailsPage`, `UsersPage`)
- [ ] Wire the 4 non-filtering search inputs (`ProductsPage`, `InventoryPage`, `OrdersPage`, `PurchaseOrdersPage`) + AppBar search & filter buttons
- [ ] Wire empty `() {}` callbacks (notification bells, overflow menus, Privacy Policy / Terms)
- [ ] Build `RbacService` to enforce role permissions from Firestore `roles/{role}`

#### Architecture, Assets, Testing & Release
- [ ] Create `domain/` & `data/` layers (entities, models, repositories) for the 9 feature modules outside `auth`
- [ ] Add missing asset files (`placeholder.png`, `onboarding1.png`) or clean up unused declarations in `pubspec.yaml`
- [ ] Unify currency formatting (`\$` vs `₹`) using `SettingsPage` currency preference
- [ ] Add unit tests, CRUD widget tests, and full-flow `integration_test/app_test.dart`
- [ ] Configure production Android `applicationId`, release signing, iOS bundle ID, and launcher icons

---

## 2. Step-by-Step How-To Guide for All Pending Work

---

### Step 1: Enable Firebase Auth, Seed Live Tables & Align Field Names

#### 1.1 Checklist
- [ ] Enable Email/Password authentication in Firebase Console
- [ ] Download Service Account JSON and run `node tool/seed_firestore.mjs`
- [ ] Create first Admin account in Authentication + `users/{uid}` document
- [ ] Align field names in `CreateOrderPage`, `InvoiceDetailsPage`, and `FirestoreService`

#### 1.2 How to Do It

1. **Enable Email/Password Sign-In:**
   - Open: `https://console.firebase.google.com/project/stockforgeeee/authentication/providers`
   - Click **Email/Password** -> Enable -> **Save**.
   - Go to **Users** tab -> **Add user** -> enter your Admin email & password -> copy the generated **User UID**.

2. **Seed All 14 Firestore Collections ("Tables"):**
   - Open: `https://console.firebase.google.com/project/stockforgeeee/settings/serviceaccounts/adminsdk`
   - Click **Generate new private key** and move the `.json` file into `d:\flutter_projects\new\`.
   - Run in PowerShell from `d:\flutter_projects\new`:
     ```powershell
     node tool/seed_firestore.mjs
     ```
   - In Firestore Console (`https://console.firebase.google.com/project/stockforgeeee/firestore/data`), open `users` and create/rename a document whose **Document ID** matches your Firebase Auth **UID**, with `role: "Admin"` and `isActive: true`.

3. **Fix Schema Field Mismatches in Code:**
   - **`lib/features/orders/presentation/pages/create_order_page.dart` (lines 84–102):** Change `'lineItems'`, `'expectedDelivery'`, `'discount'`, `'tax'` to match `FIREBASE_DATABASE_SCHEMA.md` (`'items'`, `'expectedDeliveryDate'`, `'discountAmount'`, `'taxAmount'`, `'status': 'Pending'`, `'paymentStatus': 'Unpaid'`).
   - **`lib/features/reports/presentation/pages/invoice_details_page.dart` (lines 425–430):** Pass the selected invoice document ID (`widget.invoice?['id']`) instead of hardcoded `'INV-2023-001'`, and update `'status': 'Paid'` instead of `'paymentStatus': 'Paid'`.
   - **`lib/core/services/firestore_service.dart` (lines 140–144):** Align `stock_adjustments` log keys (`previousQty`, `newQty`, `adjustedByUserId`) with `FIREBASE_DATABASE_SCHEMA.md`.

---

### Step 2: Replace Hardcoded Lists with Live Firestore Reads

#### 2.1 Checklist (Pages Still Using Hardcoded Mock Data)
- [ ] `lib/features/dashboard/presentation/pages/dashboard_page.dart` (KPIs, alerts, chart, recent orders, user greeting)
- [ ] `lib/features/products/presentation/pages/products_page.dart` (`_products`)
- [ ] `lib/features/customers/presentation/pages/customers_page.dart` (`_customers`)
- [ ] `lib/features/customers/presentation/pages/customer_details_page.dart` (customer info + recent orders/invoices)
- [ ] `lib/features/suppliers/presentation/pages/suppliers_page.dart` (`_suppliers`)
- [ ] `lib/features/suppliers/presentation/pages/supplier_details_page.dart` (supplier info + supplied products)
- [ ] `lib/features/inventory/presentation/pages/inventory_page.dart` (`_inventoryItems`)
- [ ] `lib/features/inventory/presentation/pages/stock_details_page.dart` (warehouse totals & aisles)
- [ ] `lib/features/orders/presentation/pages/orders_page.dart` (`_salesOrders`)
- [ ] `lib/features/orders/presentation/pages/purchase_orders_page.dart` (`_purchaseOrders`)
- [ ] `lib/features/orders/presentation/pages/order_details_page.dart` (PO fields, line items, totals)
- [ ] `lib/features/orders/presentation/pages/sales_order_details_page.dart` (SO fields, items, totals)
- [ ] `lib/features/reports/presentation/pages/invoices_page.dart` (`_invoices`)
- [ ] `lib/features/reports/presentation/pages/invoice_details_page.dart` (invoice fields, products, summary)
- [ ] `lib/features/reports/presentation/pages/report_details_page.dart` (metrics, `ReportTable`, top items)
- [ ] `lib/features/profile/presentation/pages/users_page.dart` (`_allUsers`)
- [ ] `lib/features/profile/presentation/pages/roles_permissions_page.dart` (`_permissions` load)

#### 2.2 How to Do It (Standard `StreamBuilder` Pattern)

Use the already-registered `FirestoreService` from `Provider` (`context.read<FirestoreService>()`) and your existing core widgets (`AppLoader`, `AppError`, `AppEmptyState`):

```dart
StreamBuilder<List<Map<String, dynamic>>>(
  stream: context.read<FirestoreService>().watch('products', orderBy: 'createdAt'),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const AppLoader();
    }
    if (snapshot.hasError) {
      return AppError(message: 'Failed to load products: ${snapshot.error}');
    }
    final items = snapshot.data ?? const [];
    final query = _searchController.text.trim().toLowerCase();
    final filtered = items.where((p) {
      if (query.isEmpty) return true;
      final name = (p['name'] ?? '').toString().toLowerCase();
      final sku = (p['sku'] ?? '').toString().toLowerCase();
      final category = (p['category'] ?? '').toString().toLowerCase();
      return name.contains(query) || sku.contains(query) || category.contains(query);
    }).toList();

    if (filtered.isEmpty) {
      return const AppEmptyState(
        title: 'No products found',
        message: 'Add your first product or adjust your search filter.',
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildProductCard(filtered[index]),
    );
  },
)
```

> **Tip for `CustomerDetailsPage` & `SupplierDetailsPage`:** Query related records using `.collection('sales_orders').where('customerId', isEqualTo: customer['id']).snapshots()` (the composite indexes for this are already deployed in `firestore.indexes.json`!).

---

### Step 3: Wire Route Arguments, Edit Pages & Delete Actions

#### 3.1 Checklist
- [ ] Pass `arguments` in `lib/app/router/app_router.dart` for `EditProductPage`, `CustomerDetailsPage`, `SupplierDetailsPage`, `StockDetailsPage`, `StockAdjustmentPage`, `OrderDetailsPage`, `SalesOrderDetailsPage`, `ReportDetailsPage`, `InvoiceDetailsPage`
- [ ] Update `ProductsPage` Edit button (line 382) to pass `arguments: product`
- [ ] Wire `EditProductPage` (`lib/features/products/presentation/pages/edit_product_page.dart`) to `FirestoreService.update('products', id, ...)`
- [ ] Wire `EditCustomerPage` (`lib/features/customers/presentation/pages/edit_customer_page.dart`) to `FirestoreService.update('customers', id, ...)`
- [ ] Create dedicated `lib/features/suppliers/presentation/pages/edit_supplier_page.dart` (or ensure `AddSupplierPage` handles edit mode via `widget.supplier != null` cleanly)
- [ ] Create `lib/features/orders/presentation/pages/create_sales_order_page.dart` (or add an Order Type toggle on `CreateOrderPage` so users can create Sales Orders too)
- [ ] Wire Delete confirmation dialogs + `FirestoreService.delete(...)` on:
  - [ ] `ProductDetailsPage`
  - [ ] `CustomerDetailsPage` (currently shows `'Delete Customer tapped'`)
  - [ ] `SalesOrderDetailsPage` (currently shows `'Delete sales order requested'`)
  - [ ] `SupplierDetailsPage` (via overflow menu)
  - [ ] `OrderDetailsPage` (`Save Draft` / `Save Changes` / `Add Item` / `Delete`)

#### 3.2 How to Do It

1. **Update `AppRouter` (`lib/app/router/app_router.dart`):**
   ```dart
   case RouteNames.editProduct:
     final product = settings.arguments as Map<String, dynamic>?;
     return MaterialPageRoute(
       builder: (_) => EditProductPage(product: product),
     );
   ```
   Do the same for `customerDetails`, `supplierDetails`, `stockDetails`, `stockAdjustment`, `orderDetails`, `salesOrderDetails`, `reportDetails`, and `invoiceDetails`.

2. **Reusable Delete Confirmation Pattern:**
   ```dart
   Future<void> _confirmDelete({
     required String title,
     required String collection,
     required String docId,
   }) async {
     final confirmed = await showDialog<bool>(
       context: context,
       builder: (ctx) => AlertDialog(
         title: Text('Delete $title'),
         content: const Text('This action cannot be undone. Continue?'),
         actions: [
           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
           ElevatedButton(
             style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
             onPressed: () => Navigator.pop(ctx, true),
             child: const Text('Delete'),
           ),
         ],
       ),
     );
     if (confirmed != true || !mounted) return;
     await context.read<FirestoreService>().delete(collection, docId);
     if (!mounted) return;
     Navigator.pop(context);
   }
   ```

---

### Step 4: Fix Search Bars, Filter Modals & Empty `() {}` Callbacks

#### 4.1 Checklist
- [ ] Wire `_searchController` `onChanged: (_) => setState(() {})` + filter logic on:
  - [ ] `ProductsPage`
  - [ ] `InventoryPage`
  - [ ] `OrdersPage`
  - [ ] `PurchaseOrdersPage`
- [ ] Wire empty Filter buttons (`onTap: () {}`) with `showModalBottomSheet`:
  - [ ] `ProductsPage` (filter by Category & Stock Status)
  - [ ] `OrdersPage` (filter by Status: `All`, `Pending`, `Confirmed`, `Delivered`)
  - [ ] `PurchaseOrdersPage` (filter by Status: `All`, `Draft`, `Pending`, `Approved`, `Completed`)
- [ ] Wire empty AppBar Search icons (`onPressed: () {}`) to focus the search field (using a `FocusNode`) on `ProductsPage`, `CustomersPage`, `SuppliersPage`, `OrdersPage`, `PurchaseOrdersPage`, `ReportsPage`, `InvoicesPage`, `UsersPage`, `InvoiceDetailsPage`
- [ ] Create `lib/features/notifications/presentation/pages/notifications_page.dart` and open it from the bell icons on `DashboardPage` (line 160) & `InventoryPage` (line 121)
- [ ] Create `lib/features/profile/presentation/pages/legal_document_page.dart` and open it from `SettingsPage` (`Privacy Policy` & `Terms & Conditions`, line 434)
- [ ] Wire `OrderDetailsPage` `more_vert` (line 75), `SupplierDetailsPage` `more_vert` (line 83), `InvoicesPage` action (line 180), and `RolesPermissionsPage` AppBar action (line 113)

#### 4.2 How to Do It

1. **Instant Search Wiring (`TextField`):**
   - Add `final FocusNode _searchFocusNode = FocusNode();` (dispose it in `dispose()`).
   - On AppBar search icon: `onPressed: () => _searchFocusNode.requestFocus()`.
   - On `TextField`: pass `focusNode: _searchFocusNode` and `onChanged: (_) => setState(() {})`.

2. **Bottom-Sheet Filter Modal:**
   - Follow the working pattern already in `lib/features/users/presentation/pages/users_page.dart` (`_showFilterModal`), storing `_selectedStatusFilter = 'All'` in State and combining it with `_searchController.text` inside the list filter.

---

### Step 5: Complete Profile, Password Change, Settings Logout & RBAC

#### 5.1 Checklist
- [ ] Load logged-in user's name/email/role from `FirebaseAuth.instance.currentUser` + `users/{uid}` in `ProfilePage` & `DashboardPage`
- [ ] Wire `ProfilePage` `"Save Changes"` to update `users/{uid}` and `FirebaseAuth.currentUser?.updateDisplayName(...)`
- [ ] Wire `ProfilePage` `"Change Password"` (line 268) to validate current/new/confirm fields, re-authenticate (`EmailAuthProvider.credential`), and call `user.updatePassword(...)`
- [ ] Fix `SettingsPage` Logout (lines 230–233) to call `await context.read<AppSession>().signOut()` + `pushNamedAndRemoveUntil(RouteNames.login, (_) => false)`
- [ ] Wire `UsersPage` Add/Edit/Delete user actions to Firestore `users`
- [ ] Load `RolesPermissionsPage` toggles from Firestore `roles/{role}` instead of hardcoded map
- [ ] Create `lib/core/services/rbac_service.dart` and guard admin-only screens (`UsersPage`, `RolesPermissionsPage`) and delete actions

#### 5.2 How to Do It

1. **Change Password in `ProfilePage`:**
   ```dart
   final user = FirebaseAuth.instance.currentUser;
   if (user == null || user.email == null) return;
   final cred = EmailAuthProvider.credential(
     email: user.email!,
     password: _currentPasswordController.text,
   );
   await user.reauthenticateWithCredential(cred);
   await user.updatePassword(_newPasswordController.text);
   ```

2. **RBAC Guard (`lib/core/services/rbac_service.dart`):**
   - Create a `ChangeNotifier` / `Provider` that listens to `users/{uid}` -> fetches `roles/{role.toLowerCase()}` -> exposes `bool can(String permissionKey)`.
   - Hide or disable restricted buttons/menu items using `context.watch<RbacService>().can('manageUsers')`.

---

### Step 6: Build Clean Architecture `domain/` & `data/` Layers

#### 6.1 Checklist
Create `domain/entities/`, `domain/repositories/`, `data/models/`, and `data/repositories/` for the 9 modules outside `auth`:
- [ ] `dashboard`
- [ ] `products`
- [ ] `customers`
- [ ] `suppliers`
- [ ] `inventory`
- [ ] `stock_adjustment`
- [ ] `orders`
- [ ] `reports`
- [ ] `profile`

#### 6.2 How to Do It
Follow the structure already used in `lib/features/auth/`:
1. **Entity** (`domain/entities/product.dart`): immutable Dart class with `const` constructor.
2. **Model** (`data/models/product_model.dart`): extends `Product`, adds `factory ProductModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc)` and `Map<String, dynamic> toFirestore()`.
3. **Repository Interface** (`domain/repositories/product_repository.dart`): `Stream<List<Product>> watchProducts()`, `Future<void> createProduct(Product)`, `Future<void> updateProduct(Product)`, `Future<void> deleteProduct(String id)`.
4. **Repository Impl** (`data/repositories/product_repository_impl.dart`): wraps `FirestoreService`.
5. **Register Repositories** in `MultiProvider` inside `lib/app/app.dart` (or inject via `Provider`).

---

### Step 7: Fix Missing Assets, Currency Formatting & Dead Widgets

#### 7.1 Checklist
- [ ] Add `assets/images/placeholders/placeholder.png` and `assets/images/onboarding/onboarding1.png` (or remove unused entries from `lib/core/constants/asset_constants.dart`)
- [ ] Populate or remove `.gitkeep`-only folders in `pubspec.yaml` (`assets/icons/*`, `assets/images/products/`, `assets/images/onboarding/`)
- [ ] Unify currency formatting (`\$` vs `₹`) via `Formatters.formatCurrency(amount, currencyCode)` driven by `SettingsPage` (`settings_currency`)
- [ ] Remove or adopt unused legacy widgets (`lib/features/dashboard/presentation/widgets/recent_orders.dart`, unused `ProductCard`, `OrderCard`, etc.)

#### 7.2 How to Do It
1. Update `lib/core/utils/formatters.dart`:
   ```dart
   static String formatCurrency(double amount, {String currency = 'USD'}) {
     final symbol = switch (currency) {
       'INR' => '₹',
       'EUR' => '€',
       'GBP' => '£',
       _ => '\$',
     };
     return '$symbol${amount.toStringAsFixed(2)}';
   }
   ```
2. Provide a small `SettingsController` (`ChangeNotifier`) in `MultiProvider` so changing currency in `SettingsPage` updates Dashboard, Products, Orders, and Invoices immediately.

---

### Step 8: Expand Tests & Configure Production Release Builds

#### 8.1 Checklist
- [ ] Add unit tests in `test/unit/` for `Validators`, `Formatters`, `FirestoreService`, `ExportService`, `PersistentStorageService`, `AppSession`, and all new models/repositories
- [ ] Update `test/widget/` tests to use mocked providers/streams instead of static text assertions, and add form/CRUD/filter tests
- [ ] Expand `integration_test/app_test.dart` for full Login -> Dashboard -> CRUD -> Stock Adjustment -> Reports -> Logout flow
- [ ] Update `android/app/build.gradle.kts` (`applicationId`, `namespace`, release `signingConfig`)
- [ ] Update `ios/Runner/Info.plist` (`CFBundleDisplayName` -> `StockForge`) & iOS Bundle ID
- [ ] Generate platform app icons & splash screens
- [ ] Run final verification commands cleanly

#### 8.2 How to Run Verification & Builds

```powershell
# 1. Format code
dart format lib test integration_test

# 2. Static analysis (must report: No issues found!)
flutter analyze

# 3. Unit & Widget tests (must pass 100%)
flutter test

# 4. Integration test (on connected emulator/device)
flutter test integration_test/app_test.dart

# 5. Build release binaries
flutter build apk --release
flutter build windows --release
```
