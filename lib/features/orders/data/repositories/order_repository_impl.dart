import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/purchase_order_model.dart';
import '../models/sales_order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  OrderRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<SalesOrder>> watchSalesOrders() {
    return _firestoreService
        .watch('sales_orders', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => SalesOrderModel.fromMap(d)).toList());
  }

  @override
  Stream<List<PurchaseOrder>> watchPurchaseOrders() {
    return _firestoreService
        .watch('purchase_orders', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => PurchaseOrderModel.fromMap(d)).toList());
  }

  @override
  Future<String> createSalesOrder(SalesOrder order) {
    return _firestoreService.create(
      'sales_orders',
      SalesOrderModel.fromEntity(order).toMap(),
      id: order.id.isEmpty ? null : order.id,
    );
  }

  @override
  Future<void> updateSalesOrderStatus(String id, String status) {
    return _firestoreService.update('sales_orders', id, {'status': status});
  }

  @override
  Future<void> deleteSalesOrder(String id) {
    return _firestoreService.delete('sales_orders', id);
  }

  @override
  Future<String> createPurchaseOrder(PurchaseOrder order) {
    return _firestoreService.create(
      'purchase_orders',
      PurchaseOrderModel.fromEntity(order).toMap(),
      id: order.id.isEmpty ? null : order.id,
    );
  }

  @override
  Future<void> updatePurchaseOrder(PurchaseOrder order) {
    return _firestoreService.update(
      'purchase_orders',
      order.id,
      PurchaseOrderModel.fromEntity(order).toMap(),
    );
  }

  @override
  Future<void> deletePurchaseOrder(String id) {
    return _firestoreService.delete('purchase_orders', id);
  }
}
