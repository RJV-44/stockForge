import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/stock_adjustment.dart';
import '../../domain/repositories/stock_adjustment_repository.dart';
import '../models/stock_adjustment_model.dart';

class StockAdjustmentRepositoryImpl implements StockAdjustmentRepository {
  StockAdjustmentRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  StockAdjustmentRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<StockAdjustment>> watchHistory({String? productId}) {
    var query = _firestoreService
        .collection('stock_adjustments')
        .orderBy('createdAt', descending: true);
    if (productId != null && productId.isNotEmpty) {
      query = query.where('productId', isEqualTo: productId);
    }
    return query.snapshots().map(
      (snap) => snap.docs
          .map((doc) => StockAdjustmentModel.fromMap(doc.data(), id: doc.id))
          .toList(),
    );
  }

  @override
  Future<void> applyAdjustment({
    required String productId,
    required String warehouseId,
    required int quantity,
    required String adjustmentType,
    required String reason,
  }) {
    return _firestoreService.adjustStock(
      productId: productId,
      warehouseId: warehouseId,
      quantity: quantity,
      adjustmentType: adjustmentType,
      reason: reason,
    );
  }
}
