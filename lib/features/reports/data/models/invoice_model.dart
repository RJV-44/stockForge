import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../orders/domain/entities/order_line_item.dart';
import '../../domain/entities/invoice.dart';

class InvoiceModel extends Invoice {
  const InvoiceModel({
    required super.id,
    required super.invoiceNumber,
    required super.salesOrderId,
    required super.salesOrderNumber,
    required super.customerId,
    required super.customerName,
    super.customerPhone,
    super.customerEmail,
    super.invoiceDate,
    super.dueDate,
    required super.status,
    required super.items,
    required super.subtotal,
    super.taxPercent,
    super.taxAmount,
    super.discountAmount,
    required super.grandTotal,
    super.paidAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((e) => OrderLineItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return InvoiceModel(
      id: id ?? (map['id'] ?? '').toString(),
      invoiceNumber: (map['invoiceNumber'] ?? '').toString(),
      salesOrderId: (map['salesOrderId'] ?? '').toString(),
      salesOrderNumber: (map['salesOrderNumber'] ?? '').toString(),
      customerId: (map['customerId'] ?? '').toString(),
      customerName: (map['customerName'] ?? '').toString(),
      customerPhone: (map['customerPhone'] ?? '').toString(),
      customerEmail: (map['customerEmail'] ?? '').toString(),
      invoiceDate: _parseDate(map['invoiceDate']),
      dueDate: _parseDate(map['dueDate']),
      status: (map['status'] ?? map['paymentStatus'] ?? 'Unpaid').toString(),
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxPercent: (map['taxPercent'] as num?)?.toDouble() ?? 8.0,
      taxAmount: (map['taxAmount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0.0,
      paidAt: _parseDate(map['paidAt']),
    );
  }

  factory InvoiceModel.fromEntity(Invoice invoice) {
    return InvoiceModel(
      id: invoice.id,
      invoiceNumber: invoice.invoiceNumber,
      salesOrderId: invoice.salesOrderId,
      salesOrderNumber: invoice.salesOrderNumber,
      customerId: invoice.customerId,
      customerName: invoice.customerName,
      customerPhone: invoice.customerPhone,
      customerEmail: invoice.customerEmail,
      invoiceDate: invoice.invoiceDate,
      dueDate: invoice.dueDate,
      status: invoice.status,
      items: invoice.items,
      subtotal: invoice.subtotal,
      taxPercent: invoice.taxPercent,
      taxAmount: invoice.taxAmount,
      discountAmount: invoice.discountAmount,
      grandTotal: invoice.grandTotal,
      paidAt: invoice.paidAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'invoiceNumber': invoiceNumber,
      'salesOrderId': salesOrderId,
      'salesOrderNumber': salesOrderNumber,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      if (invoiceDate != null) 'invoiceDate': Timestamp.fromDate(invoiceDate!),
      if (dueDate != null) 'dueDate': Timestamp.fromDate(dueDate!),
      'status': status,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'taxPercent': taxPercent,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'grandTotal': grandTotal,
      if (paidAt != null) 'paidAt': Timestamp.fromDate(paidAt!),
    };
  }
}
