import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/features/products/presentation/pages/add_product_page.dart';
import 'package:hardware_management_system/features/products/presentation/pages/product_details_page.dart';
import 'package:hardware_management_system/features/profile/presentation/pages/legal_document_page.dart';
import 'package:hardware_management_system/features/suppliers/presentation/pages/edit_supplier_page.dart';

void main() {
  testWidgets('EditSupplierPage renders pre-filled supplier data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EditSupplierPage(
          supplier: {
            'id': 'sup_001',
            'name': 'Global Hardware Solutions',
            'contactPerson': 'Jane Smith',
            'phone': '+1 555 012 3456',
            'email': 'jane@globalhw.com',
          },
        ),
      ),
    );

    expect(find.text('Edit Supplier'), findsOneWidget);
    expect(find.text('Global Hardware Solutions'), findsOneWidget);
    expect(find.text('Jane Smith'), findsOneWidget);
  });

  testWidgets('LegalDocumentPage renders title and legal text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentPage(
          title: 'Privacy Policy',
          content: LegalDocumentPage.privacyPolicyText,
        ),
      ),
    );

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.textContaining('Cloud Firestore'), findsOneWidget);
  });

  testWidgets('ProductDetailsPage displays passed product argument', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProductDetailsPage(
          product: {
            'name': 'Bosch Hammer Drill',
            'category': 'Power Tools',
            'status': 'In Stock',
            'price': '\$240.00',
            'stock': '18 units',
          },
        ),
      ),
    );

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Bosch Hammer Drill'), findsOneWidget);
    expect(find.text('\$240.00'), findsOneWidget);
  });

  testWidgets('AddProductPage validates required fields on submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddProductPage()));

    await tester.ensureVisible(find.text('Save Product'));
    await tester.tap(find.text('Save Product'));
    await tester.pump();

    expect(find.text('Product name is required'), findsOneWidget);
  });
}
