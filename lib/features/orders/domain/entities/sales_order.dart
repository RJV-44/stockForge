import 'order_line_item.dart';

class SalesOrder {
  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String deliveryAddress;
  final DateTime? orderDate;
  final DateTime? deliveryDate;
  final String status;
  final List<OrderLineItem> items;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double discountAmount;
  final double grandTotal;
  final String invoiceId;
  final String notes;
  final String createdBy;

  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    this.deliveryAddress = '',
    this.orderDate,
    this.deliveryDate,
    required this.status,
    required this.items,
    required this.subtotal,
    this.taxRate = 0.08,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
    required this.grandTotal,
    this.invoiceId = '',
    this.notes = '',
    this.createdBy = '',
  });
}
