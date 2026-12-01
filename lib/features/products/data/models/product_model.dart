import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.category,
    required super.brand,
    required super.sku,
    required super.purchasePrice,
    required super.sellingPrice,
    required super.stockQuantity,
    super.minStockLevel,
    super.unit,
    required super.status,
    super.supplierId,
    super.supplierName,
    super.description,
    super.imageUrl,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final stock = (map['stockQuantity'] as num?)?.toInt() ?? 0;
    final minStock = (map['minStockLevel'] as num?)?.toInt() ?? 10;
    final derivedStatus = stock == 0
        ? 'Out of Stock'
        : stock <= minStock
        ? 'Low Stock'
        : 'In Stock';

    return ProductModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      brand: (map['brand'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      purchasePrice: (map['purchasePrice'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (map['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: stock,
      minStockLevel: minStock,
      unit: (map['unit'] ?? 'units').toString(),
      status: (map['status'] ?? derivedStatus).toString(),
      supplierId: (map['supplierId'] ?? '').toString(),
      supplierName: (map['supplierName'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
    );
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      category: product.category,
      brand: product.brand,
      sku: product.sku,
      purchasePrice: product.purchasePrice,
      sellingPrice: product.sellingPrice,
      stockQuantity: product.stockQuantity,
      minStockLevel: product.minStockLevel,
      unit: product.unit,
      status: product.status,
      supplierId: product.supplierId,
      supplierName: product.supplierName,
      description: product.description,
      imageUrl: product.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'nameLower': name.toLowerCase(),
      'category': category,
      'brand': brand,
      'sku': sku,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'stockQuantity': stockQuantity,
      'minStockLevel': minStockLevel,
      'unit': unit,
      'status': status,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
