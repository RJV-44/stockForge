# StockForge (Hardware Management System) — Detailed Project Completion Checklist

> **Project Root:** `d:\flutter_projects\new`  
> **Current State:** 33 UI pages routed and visually built (`WIDGET_TREES.md`), `EmailService` OTP Demo/SMTP service implemented, and `auth` domain/data skeleton created.  
> **Remaining Goal:** Convert all static UI screens, mock lists, and placeholder actions into a persistent, API-backed, tested, production-ready Flutter app.

---

## Completion Progress Overview

| Phase | Area | Status |
| :--- | :--- | :--- |
| **Phase 1** | Critical Bugs, Wrong Screens & Broken Routes | `[ ]` Not Started |
| **Phase 2** | State Management, Architecture & Local Storage | `[ ]` Not Started |
| **Phase 3** | Backend API Integration & Auth Session Flow | `[ ]` Not Started |
| **Phase 4** | Feature Modules — Core Business Logic & CRUD | `[ ]` Not Started |
| **Phase 5** | Search, Filters, Exports, Charts & RBAC | `[ ]` Not Started |
| **Phase 6** | Assets, Currency/Localization & Code Cleanup | `[ ]` Not Started |
| **Phase 7** | Unit, Widget & Integration Testing | `[ ]` Not Started |
| **Phase 8** | Android / iOS / Desktop Release Configuration | `[ ]` Not Started |

---

## Phase 1: Critical Bugs, Wrong Screens & Broken Routes

### 1.1 Fix Mismatched & Missing Screens
- [ ] **Rebuild `ProductDetailsPage` with actual Product UI** (`lib/features/products/presentation/pages/product_details_page.dart`)
  - Currently displays `#PO-1024`, `"Purchase Order ID"`, `"Edit Purchase Order"`, and `"Delete Purchase Order"` instead of product information.
  - Replace with product image/icon, SKU, category, brand, purchase price, selling price, current stock & min stock threshold, supplier info, description, **Edit Product** (`RouteNames.editProduct` with product argument), and **Delete Product** (confirmation dialog + delete action).
- [ ] **Create `EditSupplierPage` & Wire Route**
  - Currently `lib/features/suppliers/presentation/pages/supplier_details_page.dart` (line 64) navigates to `RouteNames.addSupplier` when tapping the Edit icon.
  - Add `EditSupplierPage` under `lib/features/suppliers/presentation/pages/edit_supplier_page.dart`, register `RouteNames.editSupplier` in `lib/app/router/route_names.dart`, and pass the selected supplier object in `lib/app/router/app_router.dart`.

### 1.2 Fix Broken Navigation & Route Arguments
- [ ] **Fix `ReportsPage` Card Routes** (`lib/features/reports/presentation/pages/reports_page.dart`, lines 17–60)
  - `Supplier Report` currently routes to `RouteNames.addSupplier` -> update to supplier report / `RouteNames.reportDetails` (or `RouteNames.suppliers`).
  - `Customer Report` currently routes to `RouteNames.customerDetails` -> update to customer report / `RouteNames.customers`.
  - `Invoice Report` currently routes to `RouteNames.invoiceDetails` -> update to `RouteNames.invoices` / invoice report.
  - `Sales Report` & `Delivery Report` both route to `RouteNames.orders` -> route `Sales Report` (and parameterized report types) to `RouteNames.reportDetails`.
- [ ] **Pass Typed Route Arguments to All Detail & Edit Pages** (`lib/app/router/app_router.dart`)
  - Currently only `OtpVerificationPage`, `ResetPasswordPage`, and `EditCustomerPage` read `settings.arguments`.
  - Update `AppRouter.generateRoute` and page constructors to accept the selected model/ID for:
    - [ ] `ProductDetailsPage` & `EditProductPage`
    - [ ] `CustomerDetailsPage`
    - [ ] `SupplierDetailsPage` & `EditSupplierPage`
    - [ ] `StockDetailsPage` & `StockAdjustmentPage`
    - [ ] `OrderDetailsPage` & `SalesOrderDetailsPage`
    - [ ] `ReportDetailsPage`
    - [ ] `InvoiceDetailsPage`

### 1.3 Fix Repo Hygiene & Text/Version Inconsistencies
- [ ] **Resolve Git Merge Conflict in `README.md`** (`README.md`, lines 1–19)
  - Remove `<<<<<<< HEAD` / `=======` conflict markers and write accurate setup, architecture, and run instructions.
- [ ] **Fix Currency Typo in `SettingsPage`** (`lib/features/profile/presentation/pages/settings_page.dart`, lines 16 & 91)
  - Change `'Doller'` to `'Dollar'` (or `'USD (\$)'`).
- [ ] **Unify App Version Strings**
  - Align `pubspec.yaml` (`1.0.0+1`), `lib/core/constants/app_constants.dart` (`1.0.0`), `SplashPage` & `LoginPage` (`Version 1.0`), and `SettingsPage` (`v2.4.0`) to a single source (`AppConstants.appVersion`).

---

## Phase 2: State Management, Architecture & Local Storage

### 2.1 Choose & Wire State Management + Dependency Injection
- [ ] **Add State Management Package** in `pubspec.yaml` (e.g., `flutter_riverpod` as noted in `README.md`, or `flutter_bloc`/`provider`).
- [ ] **Set Up App-Level Providers / DI Container** in `lib/main.dart` and `lib/app/app.dart`.
- [ ] **Remove Hardcoded `List<Map<String, dynamic>>` State from All Pages** and move data into controllers/notifiers/providers.

### 2.2 Create Missing Clean-Architecture Layers (`domain/` & `data/`)
Currently only `lib/features/auth/` has `domain/` and `data/` folders. Create `domain/entities/`, `domain/repositories/`, `data/models/`, `data/datasources/`, and `data/repositories/` for:
- [ ] **Dashboard** (`lib/features/dashboard/`): KPI summary entity, low-stock alert model, sales chart series, dashboard repository.
- [ ] **Products** (`lib/features/products/`): `Product` entity/model, category enum/model, `ProductRepository` (list, search, filter, getById, create, update, delete).
- [ ] **Customers** (`lib/features/customers/`): `Customer` entity/model, `CustomerRepository` (CRUD + customer orders/invoices lookup).
- [ ] **Suppliers** (`lib/features/suppliers/`): `Supplier` entity/model, `SupplierRepository` (CRUD + preferred status + supplier products/POs).
- [ ] **Inventory** (`lib/features/inventory/`): `Warehouse`, `StockItem`, `AisleDistribution` entities/models, `InventoryRepository`.
- [ ] **Stock Adjustment** (`lib/features/stock_adjustment/`): `StockAdjustment` entity/model (`add`, `deduct`, `damaged`, `audit`), `StockAdjustmentRepository` + adjustment history log.
- [ ] **Orders** (`lib/features/orders/`): `SalesOrder`, `PurchaseOrder`, `OrderLineItem`, `OrderStatus` entities/models, `OrderRepository` (create, update, draft, status change, delete).
- [ ] **Reports & Invoices** (`lib/features/reports/`): `ReportSummary`, `CategoryBreakdown`, `Invoice`, `InvoiceLineItem` entities/models, `ReportRepository`, `InvoiceRepository`.
- [ ] **Profile, Users & RBAC** (`lib/features/profile/`): `AppSettings`, `ManagedUser`, `RolePermission` entities/models, `UserManagementRepository`, `SettingsRepository`.

### 2.3 Persistent Local Storage
- [ ] **Replace `InMemoryStorageService`** (`lib/core/services/storage_service.dart`)
  - Implement persistent key-value storage using `shared_preferences` (for settings: language, currency, notification toggles, remember-me email).
  - Implement secure storage using `flutter_secure_storage` (for JWT/access token, refresh token, current session).
  - *(Optional if offline support is required)* Add local cache/database (`sqflite`, `drift`, or `hive`) + sync queue.

---

## Phase 3: Backend API Integration & Auth Session Flow

### 3.1 Networking Client & Environment Config
- [ ] **Create HTTP API Client Service** (`lib/core/services/api_client.dart`) using `http: ^1.6.0` (already in `pubspec.yaml`).
  - Configure `ApiConstants.baseUrl` (`lib/core/constants/api_constants.dart`) via `--dart-define` / environment config (dev, staging, production).
  - Add auth `Authorization: Bearer <token>` header injection, 401 token refresh/logout handling, timeout handling, and structured error parsing.
  - Wire `ApiResponse<T>` (`lib/shared/models/api_response.dart`) and `PaginationModel` (`lib/shared/models/pagination_model.dart`) across all remote datasources.
  - Add missing endpoint constants in `lib/core/constants/api_constants.dart` (currently missing `/customers`, `/suppliers`, `/invoices`, `/users`, `/roles`, `/dashboard`).

### 3.2 Complete Authentication & Password Recovery Flow
- [ ] **Replace Simulated Auth DataSource** (`lib/features/auth/data/datasources/auth_remote_datasource.dart`)
  - Implement real HTTP calls for `login`, `logout`, `forgotPassword`, `verifyOtp`, `resetPassword`, and `refreshToken`.
- [ ] **Persist Auth Session in `AuthRepositoryImpl`** (`lib/features/auth/data/repositories/auth_repository_impl.dart`)
  - Save/load tokens and user profile via `StorageService` instead of keeping `_currentUser` only in memory.
- [ ] **Wire `SplashPage` Session Check** (`lib/features/splash/presentation/pages/splash_page.dart`)
  - Check saved auth session on startup: go to `RouteNames.dashboard` if valid token exists, else `RouteNames.login`.
- [ ] **Wire `LoginPage` to `AuthRepository`** (`lib/features/auth/presentation/pages/login_page.dart`)
  - Replace `Future.delayed(...)` (lines 30–40) with real login call, error display, loading state, and `"Remember Me"` persistence.
- [ ] **Wire `ResetPasswordPage` to `AuthRepository`** (`lib/features/auth/presentation/pages/reset_password_page.dart`)
  - Replace `Future.delayed(...)` (lines 43–57) with real password reset API call using the verified OTP/reset token.
- [ ] **Move Production OTP Email Dispatch Server-Side** (`lib/core/config/email_config.dart`, `lib/core/services/email_service.dart`)
  - Keep client-side SMTP only for local testing/demo; in production, never bundle SMTP credentials in the Flutter binary—have the backend send & verify OTP codes.

---

## Phase 4: Feature Modules — Core Business Logic & CRUD

### 4.1 Dashboard (`lib/features/dashboard/presentation/pages/dashboard_page.dart`)
- [ ] Load logged-in user's name and avatar dynamically (remove hardcoded `'Khush Dobariya'`).
- [ ] Load real KPI counts (`Purchase Management`, `Customers`, `Invoices`, `Suppliers`) from backend/state.
- [ ] Load live Low Stock Alerts list and wire `"View All"` to `RouteNames.inventory` (filtered to low stock).
- [ ] Wire notification bell `IconButton` (line 160 `onPressed: () {}`) to an alerts/notifications sheet or page.
- [ ] Replace static `_SalesChartPainter` (lines 573–641) with real plotted sales data, axis labels, and timeframe selector (Daily / Weekly / Monthly).
- [ ] Load live Recent Orders and make each card tap open `SalesOrderDetailsPage` with that order's data.

### 4.2 Products (`lib/features/products/`)
- [ ] **Products List (`products_page.dart`)**: Load paginated products from repository, support pull-to-refresh, empty/error states, and card tap navigation with selected product argument.
- [ ] **Add Product (`add_product_page.dart`)**: Load categories and suppliers dynamically; submit form to repository and refresh product list.
- [ ] **Edit Product (`edit_product_page.dart`)**: Pre-fill from passed `Product` argument, validate, submit update to repository, and refresh list/details.
- [ ] **Delete Product**: Add confirmation dialog and repository delete call from `ProductDetailsPage`.

### 4.3 Customers (`lib/features/customers/`)
- [ ] **Customers List (`customers_page.dart`)**: Load from repository with pull-to-refresh and tap-to-details with `Customer` argument.
- [ ] **Add & Edit Customer (`add_customer_page.dart`, `edit_customer_page.dart`)**: Persist new/updated customer via repository instead of only showing a `SnackBar`.
- [ ] **Customer Details (`customer_details_page.dart`)**: Load customer profile, recent orders, and recent invoices dynamically; wire `"Delete Customer"` (line 263) to a confirmation dialog + repository delete call.

### 4.4 Suppliers (`lib/features/suppliers/`)
- [ ] **Suppliers List (`suppliers_page.dart`)**: Load from repository with preferred badge support and tap-to-details with `Supplier` argument.
- [ ] **Add & Edit Supplier (`add_supplier_page.dart` + new `edit_supplier_page.dart`)**: Persist supplier creation/updates via repository.
- [ ] **Supplier Details (`supplier_details_page.dart`)**:
  - Load supplier details, supplied products, and recent POs dynamically.
  - Wire AppBar `more_vert` button (line 69 `onPressed: () {}`) to menu actions (e.g., Toggle Preferred, Delete Supplier).

### 4.5 Inventory & Stock Adjustment (`lib/features/inventory/`, `lib/features/stock_adjustment/`)
- [ ] **Inventory List (`inventory_page.dart`)**:
  - Load real SKU quantities, stock status badges (`IN STOCK`, `LOW STOCK`, `OUT OF STOCK`), and warehouse breakdown.
  - Wire notification bell `onPressed: () {}` (line 121) to low-stock/out-of-stock notifications.
  - Wire `"Update Stock"` button on each card to open `StockAdjustmentPage` pre-selected with that product.
- [ ] **Warehouse Stock Details (`stock_details_page.dart`)**: Load live warehouse totals, reserved units, low-stock SKU count, and aisle distribution.
- [ ] **Stock Adjustment (`stock_adjustment_page.dart`)**:
  - Populate `ProductSelector` and `WarehouseSelector` from live repositories instead of hardcoded dropdown items.
  - Submit adjustment (`add`, `deduct`, `damaged`, `audit`) to repository, recalculate inventory counts across Inventory/Products/Dashboard, and store an audit trail.

### 4.6 Orders (`lib/features/orders/`)
- [ ] **Sales Orders (`orders_page.dart`) & Purchase Orders (`purchase_orders_page.dart`)**:
  - Load live paginated orders from repository; tap opens `SalesOrderDetailsPage` / `OrderDetailsPage` with order ID/object.
- [ ] **Create Order (`create_order_page.dart`)**:
  - Replace hardcoded default date (`'10/27/2023'`) with `DateTime.now()` + interactive `showDatePicker` for order date & expected delivery date.
  - Load suppliers/customers and products dynamically.
  - Support multiple line items (add/remove rows), auto-calculated line subtotals, tax, discount, and grand total.
  - Support creating both **Purchase Orders** and **Sales Orders** (currently only `"Create Purchase Order"` exists).
- [ ] **Edit Purchase Order (`order_details_page.dart`)**:
  - Wire `"Add Item"`, quantity/price editing, dynamic subtotal/discount/tax/total calculation, `"Save Draft"`, `"Save Changes"`, and AppBar `more_vert` (line 81 `onPressed: () {}` — e.g., Mark Received, Cancel PO, Delete PO).
- [ ] **Sales Order Details (`sales_order_details_page.dart`)**:
  - Wire status transitions (Pending -> Confirmed -> Delivered / Cancelled), `"Generate / View Invoice"`, and `"Delete Sales Order"` (line 458 `SnackBar` placeholder) with confirmation dialog + repository call.

### 4.7 Reports & Invoices (`lib/features/reports/`)
- [ ] **Reports Hub (`reports_page.dart`)**: Route each report category to `ReportDetailsPage` with the corresponding report type argument (`sales`, `purchase`, `inventory`, `supplier`, `customer`, `delivery`, `invoice`).
- [ ] **Report Details (`report_details_page.dart`)**:
  - Load live metrics, category table (`ReportTable`), and top-performing items from repository.
  - Add date-range filtering (`ReportFilter` widget exists at `lib/features/reports/presentation/widgets/report_filter.dart` but isn't wired).
  - Implement CSV/PDF export on the AppBar download button (line 18 `onPressed: () {}`).
- [ ] **Invoices List (`invoices_page.dart`)**:
  - Load live invoices; wire row/download actions (line 180 `onPressed: () {}` & line 330 `SnackBar`).
- [ ] **Invoice Details (`invoice_details_page.dart`)**:
  - Wire AppBar action (line 62 `onPressed: () {}` — e.g., Share/Print).
  - Wire `"Mark as Paid"` (line 420) to update invoice payment status in repository (and disable/hide once paid).
  - Wire `"Download Invoice"` (line 448) to generate a real PDF (e.g., `pdf` + `printing` / `share_plus` packages) and save/share it.

### 4.8 Profile, Settings, Users & Permissions (`lib/features/profile/`)
- [ ] **Profile (`profile_page.dart`)**:
  - Populate user name, email, role, and avatar from active `User` session.
  - Validate and persist profile updates on `"Save Changes"` (line 236 `SnackBar` placeholder).
  - Wire `"Change Password"` button (line 268 `onPressed: () {}`) to validate current/new/confirm password fields and call `AuthRepository` (or open change-password flow).
  - Update `"Logout"` (line 292) to call `AuthRepository.logout()`, clear tokens, and clear navigation stack (`pushNamedAndRemoveUntil`).
- [ ] **Settings (`settings_page.dart`)**:
  - Persist language, currency, and notification toggle preferences via `StorageService` / `SettingsRepository` on `"Save Settings"` (line 212).
  - Wire `"Privacy Policy"` and `"Terms & Conditions"` rows (line 385 `onTap: () {}`) to actual pages/dialogs/URLs.
  - Update `"Logout"` (line 174) to clear auth session and navigation stack.
- [ ] **Users Management (`users_page.dart`)**:
  - Load real team members from repository (remove placeholder `+91 0000000000` mock data); wire Add/Edit/Delete/Deactivate user actions to repository.
- [ ] **Roles & Permissions (`roles_permissions_page.dart`)**:
  - Persist role permission toggles on `"Save Permissions"` (line 292 `SnackBar` placeholder) via repository.

---

## Phase 5: Search, Filters & RBAC Enforcement

### 5.1 Wire Non-Functional Search Bars
Currently `CustomersPage`, `UsersPage`, `InvoicesPage`, and `SuppliersPage` filter their lists, while these 5 pages have `_searchController` attached to `TextField` **without filtering**:
- [ ] `ProductsPage` (`lib/features/products/presentation/pages/products_page.dart`)
- [ ] `InventoryPage` (`lib/features/inventory/presentation/pages/inventory_page.dart`)
- [ ] `OrdersPage` (`lib/features/orders/presentation/pages/orders_page.dart`)
- [ ] `PurchaseOrdersPage` (`lib/features/orders/presentation/pages/purchase_orders_page.dart`)
- [ ] `ReportsPage` (`lib/features/reports/presentation/pages/reports_page.dart`)

### 5.2 Wire Empty AppBar Search & Filter Buttons
- [ ] Wire AppBar search icons (`onPressed: () {}`) on:
  - [ ] `ProductsPage` (line 115)
  - [ ] `CustomersPage` (line 108)
  - [ ] `SuppliersPage` (line 124)
  - [ ] `OrdersPage` (line 111)
  - [ ] `PurchaseOrdersPage` (line 111)
  - [ ] `ReportsPage` (line 117)
  - [ ] `InvoicesPage` (line 120)
  - [ ] `UsersPage` (line 194)
- [ ] Wire Filter buttons (`onTap: () {}`) with bottom-sheet filters (status, category, date range, stock level) on:
  - [ ] `ProductsPage` (line 196)
  - [ ] `OrdersPage` (line 192)
  - [ ] `PurchaseOrdersPage` (line 195)
  - [ ] Add filter controls to `InventoryPage`, `CustomersPage`, `SuppliersPage`, and `InvoicesPage` where needed.

### 5.3 Enforce Role-Based Access Control (RBAC)
- [ ] Create a permission checker service/provider driven by the logged-in user's role (`Admin`, `Manager`, `Staff`).
- [ ] Guard sensitive routes and actions (`UsersPage`, `RolesPermissionsPage`, delete actions, stock adjustments, cost-price visibility, report exports).

---

## Phase 6: Assets, Currency/Localization & Code Cleanup

### 6.1 Fix Missing & Unused Assets
- [ ] **Add missing referenced image assets** (`lib/core/constants/asset_constants.dart`):
  - [ ] `assets/images/placeholders/placeholder.png` (used by `SupplierDetailsPage` line 609)
  - [ ] `assets/images/onboarding/onboarding1.png` (or remove unused constant)
- [ ] **Audit `.gitkeep`-only asset directories in `pubspec.yaml`**:
  - `assets/icons/common/`, `assets/icons/navigation/`, `assets/icons/orders/`, `assets/icons/products/`, `assets/icons/reports/`, `assets/images/onboarding/`, `assets/images/products/`.
  - Either add the SVG/PNG icons & product images or remove unused asset declarations.
- [ ] **Add Product Image Picker / Upload Support** (optional/if in scope) for `AddProductPage` / `EditProductPage` / `ProductDetailsPage`.

### 6.2 Currency & Localization Consistency
- [ ] **Unify Currency Formatting**: `Formatters.formatCurrency` (`lib/core/utils/formatters.dart`) hardcodes `\$`, `DashboardPage` hardcodes `₹`, and `SettingsPage` offers `Doller`/`EUR`/`INR`/`GBP`.
  - Add `intl` package (recommended in `README.md`) and drive currency symbol/formatting from the selected app setting.
- [ ] **Wire Language Selection**: If multi-language (`English (US)`, `Spanish`, `French`, `German` in `SettingsPage`) is required, add `flutter_localizations` + ARB files; otherwise restrict the dropdown to supported locales.

### 6.3 Consolidate Unused / Duplicate Widgets
- [ ] Audit unused widgets in `lib/core/widgets/` and `lib/features/*/presentation/widgets/` (e.g., `ProductCard`, `ProductFilter`, `ProductForm`, `ProductSearch`, `OrderCard`, `OrderTable`, `DashboardHeader`, `RecentOrders`, `SalesSummary`, `StatisticsCard`, `ReportCard`, `ReportFilter`, `ProfileHeader`, `ProfileMenuItem`, `SettingsItem`) vs. inline widgets inside pages—either adopt them cleanly or delete dead duplicates.

---

## Phase 7: Testing & Quality Verification

### 7.1 Unit Tests (`test/unit/`)
- [ ] Add unit tests for `Validators` (`lib/core/utils/validators.dart`) and `Formatters` (`lib/core/utils/formatters.dart`).
- [ ] Add unit tests for JSON serialization/deserialization of all models (`UserModel`, `ApiResponse`, `PaginationModel`, plus new feature models).
- [ ] Add unit tests for all repositories and state controllers/notifiers using mocked data sources.
- [ ] Expand `test/unit/email_service_test.dart` to cover OTP expiry and 5-attempt lockout.

### 7.2 Widget Tests (`test/widget/`)
- [ ] Update `test/widget/dashboard_page_test.dart` and `test/widget/figma_screens_test.dart` to inject mocked state/repositories instead of relying on hardcoded dummy strings.
- [ ] Add interaction tests for search filtering, filter bottom sheets, form validation errors, CRUD flows, and delete confirmations across all 33 pages.

### 7.3 Integration Tests (`integration_test/`)
- [ ] Expand `integration_test/app_test.dart` beyond `SplashPage` to test end-to-end journeys:
  - Login -> Dashboard -> Products CRUD -> Stock Adjustment -> Sales/Purchase Order -> Invoice Mark Paid -> Logout.

### 7.4 Static Analysis & Test Gate
- [ ] Run `flutter analyze` and resolve all warnings, lints, and deprecations.
- [ ] Run `flutter test` and verify 100% pass rate.

---

## Phase 8: Android, iOS & Windows Release Configuration

- [ ] **Android Manifest** (`android/app/src/main/AndroidManifest.xml`):
  - Add `<uses-permission android:name="android.permission.INTERNET"/>` (required for API & SMTP calls on release builds).
  - Update `android:label="hardware_management_system"` to `"StockForge"`.
- [ ] **Android Gradle & Signing** (`android/app/build.gradle.kts`):
  - Replace placeholder `applicationId = "com.example.hardware_management_system"` and `namespace` with your production reverse-domain ID.
  - Configure release `signingConfig` (remove debug signing fallback on `release` buildType).
- [ ] **iOS & Desktop Metadata**:
  - Update `ios/Runner/Info.plist` (`CFBundleDisplayName` -> `StockForge`, plus any camera/photo/file permissions if added).
  - Update iOS Bundle Identifier in Xcode project (`ios/Runner.xcodeproj/project.pbxproj`).
  - Verify `windows/runner/Runner.rc` app name and icon (`windows/runner/resources/app_icon.ico`).
- [ ] **Launcher Icons & Native Splash**:
  - Generate platform app icons (`mipmap-*`, `AppIcon.appiconset`, `app_icon.ico`) from `assets/images/logo/stockforge_emblem.png` and configure native launch screen.
- [ ] **Final Release Smoke Test**:
  - Build release binary (`flutter build apk --release` / `flutter build ios --release` / `flutter build windows --release`) and test on real devices.
