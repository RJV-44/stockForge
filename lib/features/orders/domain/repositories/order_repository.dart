import '../entities/purchase_order.dart';
import '../entities/sales_order.dart';

abstract class OrderRepository {
  Stream<List<SalesOrder>> watchSalesOrders();
  Stream<List<PurchaseOrder>> watchPurchaseOrders();
  Future<String> createSalesOrder(SalesOrder order);
  Future<void> updateSalesOrderStatus(String id, String status);
  Future<void> deleteSalesOrder(String id);
  Future<String> createPurchaseOrder(PurchaseOrder order);
  Future<void> updatePurchaseOrder(PurchaseOrder order);
  Future<void> deletePurchaseOrder(String id);
}
