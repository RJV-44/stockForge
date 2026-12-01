import '../../domain/entities/inventory_item.dart';

class InventoryItemModel extends InventoryItem {
  const InventoryItemModel({
    required super.id,
    required super.productId,
    required super.productName,
    super.subtitle,
    required super.sku,
    required super.warehouseId,
    required super.warehouseName,
    required super.availableQty,
    super.reservedQty,
    super.minimumQty,
    super.unit,
    required super.status,
  });

  factory InventoryItemModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final available = (map['availableQty'] as num?)?.toInt() ?? 0;
    final minimum = (map['minimumQty'] as num?)?.toInt() ?? 0;
    final derivedStatus = available == 0
        ? 'OUT OF STOCK'
        : available <= minimum
        ? 'LOW STOCK'
        : 'IN STOCK';

    return InventoryItemModel(
      id: id ?? (map['id'] ?? '').toString(),
      productId: (map['productId'] ?? '').toString(),
      productName: (map['productName'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      warehouseId: (map['warehouseId'] ?? '').toString(),
      warehouseName: (map['warehouseName'] ?? '').toString(),
      availableQty: available,
      reservedQty: (map['reservedQty'] as num?)?.toInt() ?? 0,
      minimumQty: minimum,
      unit: (map['unit'] ?? 'Units').toString(),
      status: (map['status'] ?? derivedStatus).toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'productId': productId,
      'productName': productName,
      'subtitle': subtitle,
      'sku': sku,
      'warehouseId': warehouseId,
      'warehouseName': warehouseName,
      'availableQty': availableQty,
      'reservedQty': reservedQty,
      'minimumQty': minimumQty,
      'unit': unit,
      'status': status,
    };
  }
}
