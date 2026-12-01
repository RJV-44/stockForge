import 'order_line_item.dart';

class PurchaseOrder {
  final String id;
  final String poNumber;
  final String supplierId;
  final String supplierName;
  final DateTime? issueDate;
  final DateTime? expectedDeliveryDate;
  final String status;
  final String paymentStatus;
  final List<OrderLineItem> items;
  final double subtotal;
  final double discountPercent;
  final double discountAmount;
  final double taxPercent;
  final double taxAmount;
  final double shippingCost;
  final double grandTotal;
  final String notes;
  final bool isDraft;
  final String createdBy;

  const PurchaseOrder({
    required this.id,
    required this.poNumber,
    required this.supplierId,
    required this.supplierName,
    this.issueDate,
    this.expectedDeliveryDate,
    required this.status,
    this.paymentStatus = 'Unpaid',
    required this.items,
    required this.subtotal,
    this.discountPercent = 0.0,
    this.discountAmount = 0.0,
    this.taxPercent = 8.5,
    this.taxAmount = 0.0,
    this.shippingCost = 0.0,
    required this.grandTotal,
    this.notes = '',
    this.isDraft = false,
    this.createdBy = '',
  });
}
