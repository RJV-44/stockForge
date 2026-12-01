import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/services/currency_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../../../shared/widgets/app_scaffold.dart';

/// Form screen for creating a customer sales order stored in `sales_orders`.
class CreateSalesOrderPage extends StatefulWidget {
  const CreateSalesOrderPage({super.key});

  @override
  State<CreateSalesOrderPage> createState() => _CreateSalesOrderPageState();
}

class _CreateSalesOrderPageState extends State<CreateSalesOrderPage> {
  final _formKey = GlobalKey<FormState>();
  final _orderDateController = TextEditingController();
  final _deliveryDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController(text: '0.00');
  final _notesController = TextEditingController();

  String? _selectedCustomerId;
  String? _selectedCustomerName;
  String? _selectedProductId;
  String? _selectedProductName;
  String _selectedProductSku = '';
  bool _isSaving = false;
  int _currentIndex = 2;

  @override
  void initState() {
    super.initState();
    _orderDateController.text = Formatters.formatDate(DateTime.now());
  }

  @override
  void dispose() {
    _orderDateController.dispose();
    _deliveryDateController.dispose();
    _addressController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onNavigationTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, RouteNames.dashboard);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, RouteNames.products);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, RouteNames.orders);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, RouteNames.reports);
        break;
      case 4:
        Navigator.pushReplacementNamed(context, RouteNames.profile);
        break;
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      controller.text = Formatters.formatDate(picked);
    }
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text.trim()) ?? 0.0;
    final subtotal = quantity * unitPrice;
    final taxAmount = subtotal * 0.08;
    final grandTotal = subtotal + taxAmount;
    final orderDate = DateTime.tryParse(_orderDateController.text) ?? DateTime.now();
    final deliveryDate = DateTime.tryParse(_deliveryDateController.text);

    setState(() => _isSaving = true);
    try {
      final orderNumber = '#SO-${DateTime.now().millisecondsSinceEpoch % 100000}';
      await context.read<FirestoreService>().create('sales_orders', {
        'orderNumber': orderNumber,
        'customerId': _selectedCustomerId ?? '',
        'customerName': _selectedCustomerName ?? '',
        'deliveryAddress': _addressController.text.trim(),
        'orderDate': Timestamp.fromDate(orderDate),
        if (deliveryDate != null)
          'deliveryDate': Timestamp.fromDate(deliveryDate),
        'status': 'Pending',
        'items': [
          {
            'productId': _selectedProductId ?? '',
            'productName': _selectedProductName ?? '',
            'sku': _selectedProductSku,
            'quantity': quantity,
            'unitPrice': unitPrice,
            'lineTotal': subtotal,
          },
        ],
        'subtotal': subtotal,
        'taxRate': 0.08,
        'taxAmount': taxAmount,
        'discountAmount': 0.0,
        'grandTotal': grandTotal,
        'invoiceId': '',
        'notes': _notesController.text.trim(),
        'createdBy': Firebase.apps.isNotEmpty
            ? FirebaseAuth.instance.currentUser?.uid ?? ''
            : '',
      });
      if (!mounted) return;
      Helpers.showSnackBar(context, 'Sales order created successfully');
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      Helpers.showSnackBar(
        context,
        'Unable to create sales order: $error',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final currencyCode = context.watch<CurrencyService>().currencyCode;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text.trim()) ?? 0.0;
    final previewTotal = quantity * unitPrice * 1.08;

    return AppScaffold(
      title: 'Create Sales Order',
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onNavigationTap,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: firestore.watch('customers'),
                builder: (context, snapshot) {
                  final customers = snapshot.data ?? const [];
                  return DropdownButtonFormField<String>(
                    initialValue: _selectedCustomerId,
                    decoration: const InputDecoration(
                      labelText: 'Customer *',
                      border: OutlineInputBorder(),
                    ),
                    items: customers
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: (c['id'] ?? '').toString(),
                            child: Text((c['name'] ?? '').toString()),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      final match = customers.cast<Map<String, dynamic>?>().firstWhere(
                        (c) => c?['id'] == value,
                        orElse: () => null,
                      );
                      setState(() {
                        _selectedCustomerId = value;
                        _selectedCustomerName = match?['name']?.toString();
                        if (_addressController.text.isEmpty &&
                            match?['address'] != null) {
                          _addressController.text = match!['address'].toString();
                        }
                      });
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Please select a customer' : null,
                  );
                },
              ),
              const SizedBox(height: 14),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: firestore.watch('products'),
                builder: (context, snapshot) {
                  final products = snapshot.data ?? const [];
                  return DropdownButtonFormField<String>(
                    initialValue: _selectedProductId,
                    decoration: const InputDecoration(
                      labelText: 'Product *',
                      border: OutlineInputBorder(),
                    ),
                    items: products
                        .map(
                          (p) => DropdownMenuItem<String>(
                            value: (p['id'] ?? '').toString(),
                            child: Text((p['name'] ?? '').toString()),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      final match = products.cast<Map<String, dynamic>?>().firstWhere(
                        (p) => p?['id'] == value,
                        orElse: () => null,
                      );
                      setState(() {
                        _selectedProductId = value;
                        _selectedProductName = match?['name']?.toString();
                        _selectedProductSku = match?['sku']?.toString() ?? '';
                        final price = (match?['sellingPrice'] as num?)?.toDouble();
                        if (price != null) {
                          _unitPriceController.text = price.toStringAsFixed(2);
                        }
                      });
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Please select a product' : null,
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _orderDateController,
                      readOnly: true,
                      onTap: () => _pickDate(_orderDateController),
                      decoration: const InputDecoration(
                        labelText: 'Order Date *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => Validators.required(v, 'Order date'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _deliveryDateController,
                      readOnly: true,
                      onTap: () => _pickDate(_deliveryDateController),
                      decoration: const InputDecoration(
                        labelText: 'Delivery Date',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Quantity *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => Validators.positiveNumber(v, 'Quantity'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unitPriceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Unit Price *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          Validators.positiveNumber(v, 'Unit price'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Delivery Address *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.required(v, 'Delivery address'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Estimated Total (incl. 8% tax): ${Formatters.formatCurrency(previewTotal, currency: currencyCode)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF48A870),
                    foregroundColor: Colors.white,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create Sales Order'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
