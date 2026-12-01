class StockAdjustment {
  final String id;
  final String productId;
  final String productName;
  final String sku;
  final String warehouseId;
  final String warehouseName;
  final String adjustmentType;
  final int quantity;
  final int previousQty;
  final int newQty;
  final String reason;
  final String adjustedByUserId;
  final String adjustedByName;

  const StockAdjustment({
    required this.id,
    required this.productId,
    this.productName = '',
    this.sku = '',
    required this.warehouseId,
    this.warehouseName = '',
    required this.adjustmentType,
    required this.quantity,
    this.previousQty = 0,
    this.newQty = 0,
    required this.reason,
    this.adjustedByUserId = '',
    this.adjustedByName = '',
  });
}
