import 'package:flutter/material.dart';

import 'add_supplier_page.dart';

/// Dedicated edit screen for updating an existing supplier record.
class EditSupplierPage extends StatelessWidget {
  const EditSupplierPage({super.key, this.supplier});

  final Map<String, dynamic>? supplier;

  @override
  Widget build(BuildContext context) {
    return AddSupplierPage(supplier: supplier ?? const <String, dynamic>{});
  }
}
