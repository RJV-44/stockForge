import '../../domain/entities/stock_adjustment.dart';

class StockAdjustmentModel extends StockAdjustment {
  const StockAdjustmentModel({
    required super.id,
    required super.productId,
    super.productName,
    super.sku,
    required super.warehouseId,
    super.warehouseName,
    required super.adjustmentType,
    required super.quantity,
    super.previousQty,
    super.newQty,
    required super.reason,
    super.adjustedByUserId,
    super.adjustedByName,
  });

  factory StockAdjustmentModel.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return StockAdjustmentModel(
      id: id ?? (map['id'] ?? '').toString(),
      productId: (map['productId'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      warehouseId: (map['warehouseId'] ?? '').toString(),
      warehouseName: (map['warehouseName'] ?? '').toString(),
      adjustmentType: (map['adjustmentType'] ?? 'add').toString(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      previousQty:
          (map['previousQty'] as num? ?? map['previousInventoryQty'] as num?)
              ?.toInt() ??
          0,
      newQty:
          (map['newQty'] as num? ?? map['newInventoryQty'] as num?)?.toInt() ??
          0,
      reason: (map['reason'] ?? '').toString(),
      adjustedByUserId:
          (map['adjustedByUserId'] ?? map['performedBy'] ?? '').toString(),
      adjustedByName: (map['adjustedByName'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'productId': productId,
      'productName': productName,
      'sku': sku,
      'warehouseId': warehouseId,
      'warehouseName': warehouseName,
      'adjustmentType': adjustmentType,
      'quantity': quantity,
      'previousQty': previousQty,
      'newQty': newQty,
      'reason': reason,
      'adjustedByUserId': adjustedByUserId,
      'adjustedByName': adjustedByName,
    };
  }
}
