import 'package:flutter/material.dart';
import '../../../../core/widgets/app_dropdown.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/firestore_service.dart';

class WarehouseSelector extends StatelessWidget {
  final String? selectedWarehouse;
  final ValueChanged<String?>? onChanged;

  const WarehouseSelector({super.key, this.selectedWarehouse, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: context.read<FirestoreService>().watch('warehouses'),
      builder: (context, snapshot) {
        final warehouses = snapshot.data ?? const [];
        final items = warehouses
            .map(
              (warehouse) => DropdownMenuItem<String>(
                value: warehouse['id'] as String?,
                child: Text(warehouse['name'] as String? ?? 'Warehouse'),
              ),
            )
            .toList();
        return AppDropdown<String>(
          label: 'Select Warehouse *',
          hint: 'Choose warehouse location',
          value: selectedWarehouse,
          items: items,
          onChanged: onChanged,
        );
      },
    );
  }
}
