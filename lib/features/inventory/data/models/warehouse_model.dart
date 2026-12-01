import '../../domain/entities/warehouse.dart';

class WarehouseModel extends Warehouse {
  const WarehouseModel({
    required super.id,
    required super.name,
    required super.location,
    required super.status,
    required super.totalUnits,
    required super.availableUnits,
    required super.reservedUnits,
    required super.lowStockSkuCount,
    super.aisles,
  });

  factory WarehouseModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawAisles = map['aisles'] as List<dynamic>? ?? const [];
    final aisles = rawAisles
        .whereType<Map>()
        .map(
          (a) => WarehouseAisle(
            name: (a['name'] ?? '').toString(),
            itemCount: (a['itemCount'] as num?)?.toInt() ?? 0,
            capacityPercent: (a['capacityPercent'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();

    return WarehouseModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      status: (map['status'] ?? 'Operational').toString(),
      totalUnits: (map['totalUnits'] as num?)?.toInt() ?? 0,
      availableUnits: (map['availableUnits'] as num?)?.toInt() ?? 0,
      reservedUnits: (map['reservedUnits'] as num?)?.toInt() ?? 0,
      lowStockSkuCount: (map['lowStockSkuCount'] as num?)?.toInt() ?? 0,
      aisles: aisles,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'location': location,
      'status': status,
      'totalUnits': totalUnits,
      'availableUnits': availableUnits,
      'reservedUnits': reservedUnits,
      'lowStockSkuCount': lowStockSkuCount,
      'aisles': aisles
          .map(
            (a) => {
              'name': a.name,
              'itemCount': a.itemCount,
              'capacityPercent': a.capacityPercent,
            },
          )
          .toList(),
    };
  }
}
