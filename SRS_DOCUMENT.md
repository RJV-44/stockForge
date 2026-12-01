# StockForge Hardware Management System

## Software Requirements Specification (SRS) Document

**Project:** StockForge Hardware Management System  
**Platform:** Cross-platform Flutter application  
**Backend:** Firebase Authentication and Cloud Firestore  
**Version:** 1.0  
**Document Status:** Project-specific SRS based on the current repository

---

# TABLE OF CONTENTS

| Sr. No. | Description | Page No. |
|---|---|---:|
| 1 | PROJECT OVERVIEW | 1 |
| 1.1 | Introduction | 1 |
| 1.2 | Problem Statement | 1 |
| 1.3 | Objectives | 1 |
| 1.4 | Scope of the Project | 1 |
| 1.5 | Intended Users | 2 |
| 1.6 | Major Functional Modules | 2 |
| 2 | SYSTEM DESIGN AND MODULARIZATION | 4 |
| 2.1 | System Design Overview | 4 |
| 2.2 | System Architecture | 4 |
| 2.3 | Module Description | 5 |
| 2.4 | System Workflow | 6 |
| 2.5 | Database Design | 7 |
| 2.6 | Request and Task Lifecycle | 7 |
| 3 | TESTING AND VERIFICATION | 9 |
| 3.1 | Purpose of Testing | 9 |
| 3.2 | Testing Approaches | 9 |
| 3.3 | Levels of Software Testing | 9 |
| 3.3.1 | Unit Testing | 9 |
| 3.3.2 | Integration Testing | 10 |
| 3.3.3 | System Testing | 11 |
| 3.4 | Black-Box, White-Box and Grey-Box Testing | 11 |
| 4 | PROJECT REVIEW AND MAINTENANCE | 12 |
| 4.1 | Project Review | 12 |
| 4.2 | Feedback Integration and Project Refinement | 12 |
| 4.3 | System Maintenance | 13 |
| 4.4 | Maintenance Requirements | 13 |
| 5 | FUTURE ENHANCEMENTS | 15 |
| 6 | SOFTWARE REQUIREMENTS SPECIFICATION (SRS) | 16 |
| 6.1 | Introduction | 16 |
| 6.2 | Overall Description | 16 |
| 6.3 | Functional Requirements | 18 |
| 6.4 | Interface Requirements | 19 |
| 6.5 | Performance Requirements | 19 |
| 6.6 | Other Non-Functional Requirements | 19 |
| 6.7 | System Models / Supporting Diagrams | 21 |
| 6.8 | Requirement Traceability | 26 |
| 6.9 | System Design | 26 |
| 6.9.1 | Module Flow | 26 |
| 6.9.2 | Data Flow Diagram - Level 0 | 27 |
| 6.9.3 | Data Flow Diagram - Level 1 and Level 2 | 28 |
| 6.9.4 | Technology Stack and Architecture | 32 |
| 6.9.5 | Work Breakdown Structure | 32 |
| 6.9.6 | System Screenshots | 32 |
| 7 | CONCLUSION | 36 |
| 8 | REFERENCES | 36 |

---

# 1. PROJECT OVERVIEW

## 1.1 Introduction

StockForge is a cross-platform hardware inventory and sales-management application developed with Flutter and Dart. It provides an interface for managing products, stock, customers, suppliers, purchase and sales orders, invoices, reports, users, roles and application settings.

The project uses Firebase for application initialization, Firebase Authentication for identity-related services, and Cloud Firestore as the planned persistent database. The implemented repository currently contains 33 routed UI pages organized in feature modules and a defined Firestore schema.

## 1.2 Problem Statement

Hardware businesses commonly manage products, warehouse stock, purchase orders, customer sales, invoices and reports through disconnected records or manual processes. These approaches may cause duplicate records, incorrect stock quantities, delayed low-stock information and weak audit trails.

The proposed system provides a central interface for inventory operations and business records. It must reduce manual errors, give authorized users timely stock information and keep inventory, order and invoice records consistent.

## 1.3 Objectives

1. Provide secure login and password-recovery functionality.
2. Maintain a structured product and supplier catalog.
3. Support customer records and customer-order relationships.
4. Track stock quantities across warehouses.
5. Record stock additions, deductions, damaged stock and stock audits.
6. Manage purchase and sales order lifecycles.
7. Produce invoice and business reports.
8. Enforce role-based access control.
9. Display dashboard KPIs, low-stock alerts and recent orders.
10. Provide responsive, accessible and maintainable Flutter screens.

## 1.4 Scope of the Project

### In Scope

- Splash, login, forgot-password, OTP verification and reset-password screens.
- Dashboard with KPIs, low-stock alerts, sales summaries and recent orders.
- Product, customer and supplier CRUD workflows.
- Warehouse and inventory viewing.
- Stock adjustment and audit history.
- Purchase order and sales order workflows.
- Invoice viewing and payment-status management.
- Reports and CSV/PDF export capabilities.
- Profile, settings, managed users and role permissions.
- Unit, widget and integration testing.

### Out of Scope for the Initial Release

- Native barcode scanner integration.
- Advanced predictive stock planning.
- Full accounting/general-ledger integration.
- Real-time hardware warehouse automation.
- Third-party payment-gateway settlement.
- Native desktop printing workflows beyond standard supported plugins.

## 1.5 Intended Users

| User | Responsibilities |
|---|---|
| Administrator | Full system configuration, user and role management, CRUD operations and reports |
| Manager | Inventory, suppliers, customers, orders, invoices and report management |
| Staff | Limited operational entry, stock updates and order processing |
| Viewer | Read-only access to permitted screens and reports |
| Customer | Future self-service order and invoice viewing, if enabled |

## 1.6 Major Functional Modules

1. **Authentication Module:** Login, logout, forgot-password, OTP verification and password reset.
2. **Dashboard Module:** KPIs, inventory alerts, sales overview and recent orders.
3. **Product Module:** Product listing, search, filters, add, edit, detail and delete.
4. **Customer Module:** Customer directory, address and GST data, recent orders and invoices.
5. **Supplier Module:** Supplier directory, payment terms, delivery information and preferred status.
6. **Inventory Module:** Stock-by-product and stock-by-warehouse information.
7. **Stock Adjustment Module:** Add, deduct, damaged, and audit adjustments.
8. **Order Module:** Sales orders, purchase orders, line items and status processing.
9. **Report and Invoice Module:** Operational reports and invoice payment details.
10. **Profile and Administration Module:** Profile, settings, managed users and permissions.

# 2. SYSTEM DESIGN AND MODULARIZATION

## 2.1 System Design Overview

The system follows a feature-first Flutter architecture. Each feature is organized by presentation, domain and data responsibilities where applicable. The UI communicates with repositories or controller/provider state rather than directly containing persistent database logic.

The current repository contains a routed static/UI implementation, authentication models and repository skeletons, Firebase initialization, an EmailService demo, and a Firestore schema definition. Static/mock content must be replaced with live repository-backed data before the production-ready state described in this SRS is complete.

## 2.2 System Architecture

```text
Presentation: Flutter Pages and Widgets
                 |
                 v
State/Controller: Future implementation layer
                 |
                 v
Repository Interface
                 |
                 v
Remote Data Source / Firebase Data Source
                 |
                 v
Firebase Auth | Cloud Firestore | Optional REST API
```

Supporting layers include:

- `lib/app`: application configuration and routing.
- `lib/core`: constants, services, utilities and shared application infrastructure.
- `lib/features`: feature-specific presentation and business modules.
- `lib/shared`: reusable widgets and common models.
- `test/unit`: unit tests.
- `test/widget`: widget tests.
- `integration_test`: integration tests.

## 2.3 Module Description

| Module | Principal Responsibility |
|---|---|
| Splash/Auth | Start-up session validation and identity flow |
| Dashboard | KPI summaries and operational shortcuts |
| Products | Product catalog maintenance |
| Customers | Customer master data and transaction history |
| Suppliers | Supplier master data and purchase relationships |
| Inventory | Warehouse stock visibility |
| Stock Adjustment | Controlled stock quantity changes and audit logs |
| Orders | Purchase and sales order lifecycle |
| Reports/Invoices | Reporting and billing/payment status |
| Profile/Admin | Account settings and authorization controls |

## 2.4 System Workflow

1. The application starts on the splash screen.
2. A valid user session is sent to the dashboard; otherwise, the user is sent to login.
3. The user authenticates with Firebase or an approved backend service.
4. The dashboard loads permitted KPIs and alerts.
5. The user selects a feature through bottom navigation or an operation card.
6. The feature repository retrieves or updates Firestore records.
7. Firestore rules validate authorization and record ownership.
8. Stock and order transactions update affected documents atomically.
9. Reports and invoice views read the resulting operational data.

## 2.5 Database Design

The planned Firestore database contains 14 collections:

- `users`
- `roles`
- `app_settings`
- `products`
- `customers`
- `suppliers`
- `warehouses`
- `inventory`
- `stock_adjustments`
- `sales_orders`
- `purchase_orders`
- `invoices`
- `notifications`
- `dashboard_stats`

Important relationships include roles-to-users, suppliers-to-products and purchase orders, warehouses-to-inventory, products-to-stock adjustments, customers-to-sales orders and invoices, and sales orders-to-invoices.

Stock adjustment operations must update `inventory.availableQty` and `products.stockQuantity` together with an immutable `stock_adjustments` audit record using a Firestore transaction.

## 2.6 Request and Task Lifecycle

### Create

1. User opens an add/create form.
2. Form validates required fields and business rules.
3. The repository sends the create request.
4. Firestore creates or rejects the document.
5. The list/detail screen refreshes.

### Update

1. The system loads an existing record.
2. Fields are pre-populated and editable according to permissions.
3. The updated values are validated.
4. The repository updates the record.
5. Timestamps and dependent summaries are refreshed.

### Delete

1. The system displays a confirmation dialog.
2. Authorization is checked.
3. Referential dependencies are validated.
4. The record is deleted or deactivated based on business policy.
5. Related views refresh and a success or error message is shown.

# 3. TESTING AND VERIFICATION

## 3.1 Purpose of Testing

Testing must verify navigation, form validation, data handling, Firebase integration, authorization, responsive rendering and the consistency of inventory transactions.

## 3.2 Testing Approaches

- Unit testing for validators, formatters, models and business rules.
- Widget testing for screens, fields, buttons and navigation.
- Integration testing for complete user flows.
- Golden/screenshot testing for critical Figma-designed screens.
- Manual system testing on representative mobile and desktop widths.
- Static analysis using `flutter analyze`.

## 3.3 Levels of Software Testing

### 3.3.1 Unit Testing

Unit tests must cover:

- OTP generation and OTP verification.
- Email validation.
- Password confirmation and reset validation.
- Numeric stock calculations.
- Order subtotal, discount, tax and grand-total calculations.
- Permission checks.
- Data model serialization/deserialization.
- Repository behavior using controlled test doubles.

### 3.3.2 Integration Testing

Integration tests must cover:

- Splash to login navigation.
- Login to dashboard navigation.
- Forgot-password and OTP-to-reset flow.
- Add/edit/delete product and customer flows.
- Stock adjustment affecting inventory and product totals.
- Purchase and sales order creation.
- Invoice status changes.
- Role-restricted access.
- Firebase authentication and Firestore read/write behavior.

### 3.3.3 System Testing

System tests must verify the complete application on supported platforms. The current integration test confirms splash-screen startup. Before release, tests must cover supported Android, iOS, web and desktop configurations as applicable.

## 3.4 Black-Box, White-Box and Grey-Box Testing

- **Black-box:** Test screens and APIs according to input/output requirements without examining implementation.
- **White-box:** Inspect routing, validators, calculations and transaction logic for branch coverage.
- **Grey-box:** Test Firestore rules and transaction behavior with known authorized and unauthorized identities.

# 4. PROJECT REVIEW AND MAINTENANCE

## 4.1 Project Review

Project review should examine functional completeness, route correctness, UI fidelity, Firebase security, test results, code quality and remaining placeholders. It should include a page-by-page comparison of implemented screens against the Figma design.

## 4.2 Feedback Integration and Project Refinement

Feedback may be gathered from users, testers and stakeholders. Issues must be classified by severity and reproducibility, assigned an owner and mapped to an SRS requirement or defect. Accepted feedback should be incorporated without changing unrelated UI behavior.

## 4.3 System Maintenance

Maintenance activities include dependency updates, Flutter/Dart migration, Firebase index and rule updates, bug fixes, security patches, performance tuning and compatibility corrections after operating-system changes.

## 4.4 Maintenance Requirements

- Preserve the feature-first folder structure.
- Keep database access out of presentation widgets.
- Add migration handling for schema changes.
- Monitor Firebase usage and query cost.
- Review Firestore security rules regularly.
- Update tests with every behavior change.
- Retain screenshots and screenshots-to-requirement mappings.
- Document configuration values and environment differences.

# 5. FUTURE ENHANCEMENTS

1. Barcode and QR-code scanning.
2. Offline stock operations with synchronization.
3. Push notifications for low stock and order deadlines.
4. Advanced sales, purchase and inventory forecasting.
5. Multi-branch and multi-warehouse support.
6. Real PDF and Excel export.
7. Payment gateway integration.
8. Supplier/customer portals.
9. Audit dashboards and detailed change history.
10. AI-assisted demand prediction and automatic reorder suggestions.

# 6. SOFTWARE REQUIREMENTS SPECIFICATION (SRS)

## 6.1 Introduction

This section provides the formal requirements for the StockForge system. Identifiers are used for traceability. “Must” denotes mandatory behavior and “should” denotes a preferred behavior.

## 6.2 Overall Description

### 6.2.1 Product Perspective

StockForge is a new Flutter client with Firebase backend services. It presents a mobile-oriented interface while remaining responsive to wider layouts.

### 6.2.2 User Characteristics

Users must be able to operate mobile touch interfaces or desktop mouse/keyboard controls. Administrative users require a basic understanding of inventory and access permissions.

### 6.2.3 Constraints

- Flutter and Dart must be used for the application.
- Firebase Authentication and Cloud Firestore are used for identity and persistence.
- The UI must follow the project asset and typography configuration.
- SMTP credentials must not be bundled in a production application binary.
- Firestore transactions must be used for stock quantity consistency.

### 6.2.4 Assumptions and Dependencies

- Internet access is available for Firebase operations.
- The configured Firebase project exists and required collections/indexes/rules are provisioned.
- The user has a role with permissions for the requested operation.
- Required fonts and local image/SVG assets remain available.

## 6.3 Functional Requirements

| ID | Requirement |
|---|---|
| FR-01 | The system shall display a splash screen during startup. |
| FR-02 | The system shall authenticate users by email and password. |
| FR-03 | The system shall allow logged-in users to log out. |
| FR-04 | The system shall support forgot-password and OTP verification workflows. |
| FR-05 | The system shall allow password reset after successful verification. |
| FR-06 | The system shall display dashboard KPIs and recent orders. |
| FR-07 | The system shall display low-stock and out-of-stock alerts. |
| FR-08 | The system shall search and filter products. |
| FR-09 | The system shall add, view, edit and delete products. |
| FR-10 | The system shall maintain customer records and addresses. |
| FR-11 | The system shall maintain supplier records and payment terms. |
| FR-12 | The system shall display warehouse stock and inventory status. |
| FR-13 | The system shall add, deduct, mark damaged and audit stock quantities. |
| FR-14 | Every stock adjustment shall maintain an audit record. |
| FR-15 | The system shall create, view and update purchase orders. |
| FR-16 | The system shall create, view and update sales orders. |
| FR-17 | The system shall calculate order line totals and grand totals. |
| FR-18 | The system shall display invoices and payment status. |
| FR-19 | The system shall allow authorized users to mark an invoice as paid. |
| FR-20 | The system shall display report summaries and date filters. |
| FR-21 | The system shall support report export where configured. |
| FR-22 | The system shall allow profile and application settings updates. |
| FR-23 | The system shall manage application users and role permissions. |
| FR-24 | The system shall prevent unauthorized role actions through UI and backend rules. |

## 6.4 Interface Requirements

### 6.4.1 User Interface

- Follow Material 3 widgets and the existing green visual theme.
- Use Inter for body text and Poppins SemiBold for supported headings.
- Preserve mobile-oriented spacing and provide horizontal scrolling for wide tables.
- Use loading, empty, success and error states.
- Support accessible labels and usable touch targets.

### 6.4.2 Hardware Interface

No specialized hardware interface is required for the initial release. Camera and barcode hardware support are future enhancements.

### 6.4.3 Software Interface

- Firebase Core for initialization.
- Firebase Authentication for identity.
- Cloud Firestore for records.
- Optional HTTP client for REST API integration.
- Flutter SVG and image assets for visual resources.

### 6.4.4 Communication Interface

- HTTPS communication for Firebase and future REST services.
- Firebase Security Rules for access enforcement.
- Server timestamps for record ordering and audit consistency.

## 6.5 Performance Requirements

| ID | Requirement |
|---|---|
| PR-01 | The splash/startup flow shall complete within 5 seconds under normal network conditions. |
| PR-02 | A local-screen navigation shall complete within 1 second. |
| PR-03 | A normal list query shall return the first page within 3 seconds under normal network conditions. |
| PR-04 | Stock adjustment transactions shall be atomic. |
| PR-05 | Lists shall use lazy building for large datasets. |

## 6.6 Other Non-Functional Requirements

### 6.6.1 Security

- Use Firebase Authentication or an approved backend session.
- Never store passwords in Firestore.
- Secure tokens and sensitive session data.
- Enforce role permissions in Firestore rules and application logic.
- Validate server-side inputs.

### 6.6.2 Availability

The mobile client should remain responsive and present a clear retry state when backend operations fail.

### 6.6.3 Reliability

Stock quantity updates shall use transactions. Failed writes shall not leave partial inventory changes.

### 6.6.4 Maintainability

Code shall follow feature-first organization, reusable widgets, immutable models where practical and repository abstractions.

### 6.6.5 Portability

The application shall use Flutter platform APIs and configuration where feasible to support Android, iOS, web and desktop targets.

### 6.6.6 Usability

Forms shall provide labels, validation, keyboard support and concise error messages. Navigation shall clearly indicate the active bottom-navigation item.

## 6.7 System Models / Supporting Diagrams

### Use Case Summary

```mermaid
flowchart LR
    A[Administrator] --> B[Manage Users and Roles]
    A --> C[Manage Products and Inventory]
    A --> D[Manage Orders and Invoices]
    A --> E[View Reports]
    F[Manager] --> C
    F --> D
    F --> E
    G[Staff] --> C
    G --> D
    H[Viewer] --> E
```

### Entity Relationship Summary

```mermaid
erDiagram
    ROLES ||--o{ USERS : assigns
    USERS ||--o| APP_SETTINGS : has
    SUPPLIERS ||--o{ PRODUCTS : supplies
    SUPPLIERS ||--o{ PURCHASE_ORDERS : receives
    PRODUCTS ||--o{ INVENTORY : tracked
    WAREHOUSES ||--o{ INVENTORY : contains
    PRODUCTS ||--o{ STOCK_ADJUSTMENTS : adjusts
    WAREHOUSES ||--o{ STOCK_ADJUSTMENTS : records
    CUSTOMERS ||--o{ SALES_ORDERS : places
    SALES_ORDERS ||--o| INVOICES : generates
    CUSTOMERS ||--o{ INVOICES : receives
```

### State Diagram: Sales Order

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Pending
    Pending --> Confirmed
    Confirmed --> Delivered
    Pending --> Cancelled
    Confirmed --> Cancelled
    Delivered --> [*]
    Cancelled --> [*]
```

## 6.8 Requirement Traceability

| Requirement | Screen/Module | Test Area |
|---|---|---|
| FR-01 to FR-05 | Splash, Login, Forgot Password, OTP, Reset Password | Login, OTP and integration tests |
| FR-06 to FR-07 | Dashboard, Inventory | Dashboard widget and integration tests |
| FR-08 to FR-09 | Products | Figma screen widget tests |
| FR-10 | Customers | Customer detail and CRUD tests |
| FR-11 | Suppliers | Supplier list/detail tests |
| FR-12 to FR-14 | Inventory, Stock Details, Stock Adjustment | Stock calculation and Firestore transaction tests |
| FR-15 to FR-17 | Purchase Orders, Create Order | Order calculation and integration tests |
| FR-18 to FR-19 | Invoices | Invoice detail widget tests |
| FR-20 to FR-21 | Reports | Report filter/export tests |
| FR-22 | Profile, Settings | Settings widget tests |
| FR-23 to FR-24 | Users, Roles & Permissions | Authorization and UI permission tests |

## 6.9 System Design

### 6.9.1 Module Flow

```text
Splash
  -> Session exists? -> Dashboard
  -> No session? -> Login -> OTP/Forgot Password -> Reset Password -> Login

Dashboard
  -> Products
  -> Customers
  -> Suppliers
  -> Inventory -> Stock Details -> Stock Adjustment
  -> Orders -> Purchase/Sales Order Details -> Create Order
  -> Reports -> Report Details -> Invoice Details
  -> Profile -> Settings / Users / Roles & Permissions
```

### 6.9.2 Data Flow Diagram - Level 0

```mermaid
flowchart LR
    U[Authorized User] -->|Actions and data| S[StockForge System]
    S -->|Screens, reports and confirmations| U
    S -->|Authentication and persistence| F[(Firebase)]
    F -->|Records and sessions| S
```

### 6.9.3 Data Flow Diagram - Level 1

```mermaid
flowchart LR
    U[User] --> A[Authentication]
    U --> D[Dashboard]
    U --> P[Product Management]
    U --> I[Inventory Management]
    U --> O[Order Management]
    U --> R[Reports and Invoices]
    U --> ADM[Administration]
    A --> DB[(Firestore)]
    D --> DB
    P --> DB
    I --> DB
    O --> DB
    R --> DB
    ADM --> DB
```

### 6.9.4 Data Flow Diagram - Level 2: Stock Adjustment

```mermaid
flowchart TD
    U[User] --> F[Select Product and Warehouse]
    F --> V[Validate Adjustment]
    V -->|Valid| T[Firestore Transaction]
    V -->|Invalid| E[Show Validation Error]
    T --> I[Update Inventory]
    T --> P[Update Product Total]
    T --> L[Create Adjustment Audit]
    I --> UI[Refresh Stock Screens]
    P --> UI
    L --> UI
```

### 6.9.5 Technology Stack and Architecture

| Area | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| UI | Material widgets |
| Backend | Firebase Cloud Firestore |
| Authentication | Firebase Authentication |
| Routing | Named routes and AppRouter |
| Assets | Flutter SVG, local fonts and images |
| Networking | HTTP package plus Firebase SDK |
| Email demo | Mailer package and EmailService |
| Testing | flutter_test, integration_test |
| Platforms | Android, iOS, web, Windows, macOS and Linux project configuration |

### 6.9.6 Work Breakdown Structure

1. Project setup and Firebase configuration.
2. UI implementation for 33 routed pages.
3. Authentication and password recovery.
4. State management and clean-architecture repositories.
5. Product, customer and supplier CRUD.
6. Inventory and stock-adjustment transactions.
7. Purchase and sales order workflows.
8. Reports and invoices.
9. Users, roles and settings.
10. Testing and bug fixes.
11. Release configuration and documentation.

### 6.9.7 System Screenshots

The repository currently includes the following visual screen groups:

- Splash and onboarding.
- Login, forgot-password, OTP and reset-password.
- Dashboard.
- Products and product details/forms.
- Customers and suppliers.
- Inventory and stock details/adjustment.
- Purchase and sales orders.
- Reports and invoices.
- Profile, settings, users and role permissions.

Screenshot insertion should use rendered output from a 440 px mobile viewport, with each screenshot labeled by route name and page purpose.

# 7. CONCLUSION

StockForge is designed as a centralized hardware inventory and order-management system. The repository contains a substantial routed Flutter UI and a Firestore schema, but several business workflows remain mock or static. The final release requires repository/backend integration, live authentication, transactional stock operations, complete CRUD, RBAC enforcement and expanded automated testing.

# 8. REFERENCES

1. Flutter Documentation: https://docs.flutter.dev/
2. Dart Documentation: https://dart.dev/
3. Firebase Documentation: https://firebase.google.com/docs
4. Cloud Firestore Documentation: https://firebase.google.com/docs/firestore
5. Firebase Authentication Documentation: https://firebase.google.com/docs/auth
6. Material Design Documentation: https://m3.material.io/
7. Project database schema: `FIREBASE_DATABASE_SCHEMA.md`
8. Project completion checklist: `PROJECT_COMPLETION_PENDING.md`
9. Widget and route documentation: `WIDGET_TREES.md`
