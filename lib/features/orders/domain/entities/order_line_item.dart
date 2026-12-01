class OrderLineItem {
  final String productId;
  final String productName;
  final String sku;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  const OrderLineItem({
    required this.productId,
    required this.productName,
    this.sku = '',
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    final qty = (map['quantity'] as num?)?.toInt() ?? 0;
    final price = (map['unitPrice'] as num?)?.toDouble() ?? 0.0;
    return OrderLineItem(
      productId: (map['productId'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      quantity: qty,
      unitPrice: price,
      lineTotal:
          (map['lineTotal'] as num? ?? map['subtotal'] as num?)?.toDouble() ??
          (qty * price),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'sku': sku,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
    };
  }
}
