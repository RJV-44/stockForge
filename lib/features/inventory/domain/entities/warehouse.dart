class WarehouseAisle {
  final String name;
  final int itemCount;
  final int capacityPercent;

  const WarehouseAisle({
    required this.name,
    required this.itemCount,
    required this.capacityPercent,
  });
}

class Warehouse {
  final String id;
  final String name;
  final String location;
  final String status;
  final int totalUnits;
  final int availableUnits;
  final int reservedUnits;
  final int lowStockSkuCount;
  final List<WarehouseAisle> aisles;

  const Warehouse({
    required this.id,
    required this.name,
    required this.location,
    required this.status,
    required this.totalUnits,
    required this.availableUnits,
    required this.reservedUnits,
    required this.lowStockSkuCount,
    this.aisles = const [],
  });
}
