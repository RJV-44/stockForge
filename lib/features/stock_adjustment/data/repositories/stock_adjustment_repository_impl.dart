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
    return _firestoreService
        .watch('stock_adjustments', orderBy: 'createdAt')
        .map((docs) {
          final items = docs
              .map((doc) => StockAdjustmentModel.fromMap(doc))
              .toList();
          if (productId == null || productId.isEmpty) return items;
          return items.where((item) => item.productId == productId).toList();
        });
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
