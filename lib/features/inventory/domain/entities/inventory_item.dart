class InventoryItem {
  final String id;
  final String productId;
  final String productName;
  final String subtitle;
  final String sku;
  final String warehouseId;
  final String warehouseName;
  final int availableQty;
  final int reservedQty;
  final int minimumQty;
  final String unit;
  final String status;

  const InventoryItem({
    required this.id,
    required this.productId,
    required this.productName,
    this.subtitle = '',
    required this.sku,
    required this.warehouseId,
    required this.warehouseName,
    required this.availableQty,
    this.reservedQty = 0,
    this.minimumQty = 0,
    this.unit = 'Units',
    required this.status,
  });
}
