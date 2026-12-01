import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/order_line_item.dart';
import '../../domain/entities/sales_order.dart';

class SalesOrderModel extends SalesOrder {
  const SalesOrderModel({
    required super.id,
    required super.orderNumber,
    required super.customerId,
    required super.customerName,
    super.deliveryAddress,
    super.orderDate,
    super.deliveryDate,
    required super.status,
    required super.items,
    required super.subtotal,
    super.taxRate,
    super.taxAmount,
    super.discountAmount,
    required super.grandTotal,
    super.invoiceId,
    super.notes,
    super.createdBy,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }

  factory SalesOrderModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawItems =
        (map['items'] ?? map['lineItems']) as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((e) => OrderLineItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return SalesOrderModel(
      id: id ?? (map['id'] ?? '').toString(),
      orderNumber: (map['orderNumber'] ?? '').toString(),
      customerId: (map['customerId'] ?? '').toString(),
      customerName: (map['customerName'] ?? '').toString(),
      deliveryAddress: (map['deliveryAddress'] ?? '').toString(),
      orderDate: _parseDate(map['orderDate']),
      deliveryDate: _parseDate(map['deliveryDate']),
      status: (map['status'] ?? 'Pending').toString(),
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 0.08,
      taxAmount: (map['taxAmount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0.0,
      invoiceId: (map['invoiceId'] ?? '').toString(),
      notes: (map['notes'] ?? '').toString(),
      createdBy: (map['createdBy'] ?? '').toString(),
    );
  }

  factory SalesOrderModel.fromEntity(SalesOrder order) {
    return SalesOrderModel(
      id: order.id,
      orderNumber: order.orderNumber,
      customerId: order.customerId,
      customerName: order.customerName,
      deliveryAddress: order.deliveryAddress,
      orderDate: order.orderDate,
      deliveryDate: order.deliveryDate,
      status: order.status,
      items: order.items,
      subtotal: order.subtotal,
      taxRate: order.taxRate,
      taxAmount: order.taxAmount,
      discountAmount: order.discountAmount,
      grandTotal: order.grandTotal,
      invoiceId: order.invoiceId,
      notes: order.notes,
      createdBy: order.createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'orderNumber': orderNumber,
      'customerId': customerId,
      'customerName': customerName,
      'deliveryAddress': deliveryAddress,
      if (orderDate != null) 'orderDate': Timestamp.fromDate(orderDate!),
      if (deliveryDate != null)
        'deliveryDate': Timestamp.fromDate(deliveryDate!),
      'status': status,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'grandTotal': grandTotal,
      'invoiceId': invoiceId,
      'notes': notes,
      'createdBy': createdBy,
    };
  }
}
