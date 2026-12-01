import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/warehouse.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../models/inventory_item_model.dart';
import '../models/warehouse_model.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  InventoryRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<InventoryItem>> watchInventory() {
    return _firestoreService
        .watch('inventory')
        .map((docs) => docs.map((d) => InventoryItemModel.fromMap(d)).toList());
  }

  @override
  Stream<List<Warehouse>> watchWarehouses() {
    return _firestoreService
        .watch('warehouses')
        .map((docs) => docs.map((d) => WarehouseModel.fromMap(d)).toList());
  }

  @override
  Future<Warehouse?> getWarehouseById(String id) async {
    final doc = await _firestoreService.collection('warehouses').doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return WarehouseModel.fromMap(data, id: doc.id);
  }
}
