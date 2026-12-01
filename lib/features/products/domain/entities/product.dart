class Product {
  final String id;
  final String name;
  final String category;
  final String brand;
  final String sku;
  final double purchasePrice;
  final double sellingPrice;
  final int stockQuantity;
  final int minStockLevel;
  final String unit;
  final String status;
  final String supplierId;
  final String supplierName;
  final String description;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.brand,
    required this.sku,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stockQuantity,
    this.minStockLevel = 10,
    this.unit = 'units',
    required this.status,
    this.supplierId = '',
    this.supplierName = '',
    this.description = '',
    this.imageUrl = '',
  });
}
