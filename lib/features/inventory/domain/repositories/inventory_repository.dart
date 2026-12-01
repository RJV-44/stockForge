import '../entities/inventory_item.dart';
import '../entities/warehouse.dart';

abstract class InventoryRepository {
  Stream<List<InventoryItem>> watchInventory();
  Stream<List<Warehouse>> watchWarehouses();
  Future<Warehouse?> getWarehouseById(String id);
}
