import '../entities/stock_adjustment.dart';

abstract class StockAdjustmentRepository {
  Stream<List<StockAdjustment>> watchHistory({String? productId});
  Future<void> applyAdjustment({
    required String productId,
    required String warehouseId,
    required int quantity,
    required String adjustmentType,
    required String reason,
  });
}
