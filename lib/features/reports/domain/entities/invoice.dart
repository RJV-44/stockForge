import '../../../orders/domain/entities/order_line_item.dart';

class Invoice {
  final String id;
  final String invoiceNumber;
  final String salesOrderId;
  final String salesOrderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final DateTime? invoiceDate;
  final DateTime? dueDate;
  final String status;
  final List<OrderLineItem> items;
  final double subtotal;
  final double taxPercent;
  final double taxAmount;
  final double discountAmount;
  final double grandTotal;
  final DateTime? paidAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.salesOrderId,
    required this.salesOrderNumber,
    required this.customerId,
    required this.customerName,
    this.customerPhone = '',
    this.customerEmail = '',
    this.invoiceDate,
    this.dueDate,
    required this.status,
    required this.items,
    required this.subtotal,
    this.taxPercent = 8.0,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
    required this.grandTotal,
    this.paidAt,
  });
}
