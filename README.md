# StockForge Hardware Management System

StockForge is a cross-platform hardware inventory and sales-management
application built with Flutter and Dart. It is based on the StockForge Figma
design and includes authentication, dashboard, products, inventory, customers,
suppliers, orders, reports, invoices, profile and administration screens.

## Requirements

- Flutter SDK 3.x
- Dart 3.x
- A configured Firebase project
- Android Studio or VS Code for local development

## Setup

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Configure Firebase for the required platforms. The project already includes
   `lib/firebase_options.dart` and platform Firebase configuration files.
3. Create the Firestore collections described in
   `FIREBASE_DATABASE_SCHEMA.md`.
4. Deploy `firestore.rules` and `firestore.indexes.json`.
5. Run the application:

   ```bash
   flutter run
   ```

## Key Commands

```bash
flutter analyze
dart format lib test integration_test
flutter test
flutter test integration_test/app_test.dart
flutter build apk --release
```

## Architecture

The project uses a feature-first structure:

- `lib/app`: application theme and named routing
- `lib/core`: constants, utilities, services and reusable infrastructure
- `lib/features`: auth and business feature modules
- `lib/shared`: shared widgets and models
- `test/unit`: unit tests
- `test/widget`: widget tests
- `integration_test`: end-to-end integration tests

## Main Features

- Login and password recovery
- Dashboard KPIs and low-stock alerts
- Product, customer and supplier management
- Inventory and stock adjustments
- Purchase and sales orders
- Reports and invoices
- Profile, settings, users and role permissions

## Project Documentation

- `FIREBASE_DATABASE_SCHEMA.md`: Firestore collection and field schema
- `PROJECT_COMPLETION_PENDING.md`: implementation completion checklist
- `SRS_DOCUMENT.md`: software requirements specification
- `WIDGET_TREES.md`: implemented widget structure
- `WIDGETS_GUIDE.md`: reusable widget guidance
