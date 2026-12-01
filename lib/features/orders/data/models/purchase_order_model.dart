import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/order_line_item.dart';
import '../../domain/entities/purchase_order.dart';

class PurchaseOrderModel extends PurchaseOrder {
  const PurchaseOrderModel({
    required super.id,
    required super.poNumber,
    required super.supplierId,
    required super.supplierName,
    super.issueDate,
    super.expectedDeliveryDate,
    required super.status,
    super.paymentStatus,
    required super.items,
    required super.subtotal,
    super.discountPercent,
    super.discountAmount,
    super.taxPercent,
    super.taxAmount,
    super.shippingCost,
    required super.grandTotal,
    super.notes,
    super.isDraft,
    super.createdBy,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }

  factory PurchaseOrderModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawItems =
        (map['items'] ?? map['lineItems']) as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((e) => OrderLineItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return PurchaseOrderModel(
      id: id ?? (map['id'] ?? '').toString(),
      poNumber: (map['poNumber'] ?? '').toString(),
      supplierId: (map['supplierId'] ?? '').toString(),
      supplierName: (map['supplierName'] ?? '').toString(),
      issueDate: _parseDate(map['issueDate'] ?? map['orderDate']),
      expectedDeliveryDate: _parseDate(
        map['expectedDeliveryDate'] ?? map['expectedDelivery'],
      ),
      status: (map['status'] ?? 'Pending').toString(),
      paymentStatus: (map['paymentStatus'] ?? 'Unpaid').toString(),
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (map['discountPercent'] as num?)?.toDouble() ?? 0.0,
      discountAmount:
          (map['discountAmount'] as num? ?? map['discount'] as num?)
              ?.toDouble() ??
          0.0,
      taxPercent: (map['taxPercent'] as num?)?.toDouble() ?? 8.5,
      taxAmount:
          (map['taxAmount'] as num? ?? map['tax'] as num?)?.toDouble() ?? 0.0,
      shippingCost: (map['shippingCost'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0.0,
      notes: (map['notes'] ?? '').toString(),
      isDraft: map['isDraft'] as bool? ?? (map['status'] == 'Draft'),
      createdBy: (map['createdBy'] ?? '').toString(),
    );
  }

  factory PurchaseOrderModel.fromEntity(PurchaseOrder order) {
    return PurchaseOrderModel(
      id: order.id,
      poNumber: order.poNumber,
      supplierId: order.supplierId,
      supplierName: order.supplierName,
      issueDate: order.issueDate,
      expectedDeliveryDate: order.expectedDeliveryDate,
      status: order.status,
      paymentStatus: order.paymentStatus,
      items: order.items,
      subtotal: order.subtotal,
      discountPercent: order.discountPercent,
      discountAmount: order.discountAmount,
      taxPercent: order.taxPercent,
      taxAmount: order.taxAmount,
      shippingCost: order.shippingCost,
      grandTotal: order.grandTotal,
      notes: order.notes,
      isDraft: order.isDraft,
      createdBy: order.createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'poNumber': poNumber,
      'supplierId': supplierId,
      'supplierName': supplierName,
      if (issueDate != null) 'issueDate': Timestamp.fromDate(issueDate!),
      if (expectedDeliveryDate != null)
        'expectedDeliveryDate': Timestamp.fromDate(expectedDeliveryDate!),
      'status': status,
      'paymentStatus': paymentStatus,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'discountPercent': discountPercent,
      'discountAmount': discountAmount,
      'taxPercent': taxPercent,
      'taxAmount': taxAmount,
      'shippingCost': shippingCost,
      'grandTotal': grandTotal,
      'notes': notes,
      'isDraft': isDraft,
      'createdBy': createdBy,
    };
  }
}
