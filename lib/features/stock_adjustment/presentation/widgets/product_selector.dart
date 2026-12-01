import 'package:flutter/material.dart';
import '../../../../core/widgets/app_dropdown.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/firestore_service.dart';

class ProductSelector extends StatelessWidget {
  final String? selectedProduct;
  final ValueChanged<String?>? onChanged;

  const ProductSelector({super.key, this.selectedProduct, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: context.read<FirestoreService>().watch('products'),
      builder: (context, snapshot) {
        final products = snapshot.data ?? const [];
        final items = products
            .map(
              (product) => DropdownMenuItem<String>(
                value: product['id'] as String?,
                child: Text(product['name'] as String? ?? 'Product'),
              ),
            )
            .toList();
        return AppDropdown<String>(
          label: 'Select Product *',
          hint: 'Choose hardware product',
          value: selectedProduct,
          items: items,
          onChanged: onChanged,
        );
      },
    );
  }
}
