import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../models/dashboard_stats_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  DashboardRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  static const _emptyStats = DashboardStats(
    purchaseOrderCount: 0,
    customerCount: 0,
    invoiceCount: 0,
    supplierCount: 0,
    grossRevenue: 0.0,
    netMarginPercent: 0.0,
    salesSeries: [],
  );

  @override
  Stream<DashboardStats> watchSummary() {
    return _firestoreService.watchDoc('dashboard_stats', 'global').map((data) {
      if (data == null) return _emptyStats;
      return DashboardStatsModel.fromMap(data);
    });
  }

  @override
  Future<DashboardStats> getSummary() async {
    final data = await _firestoreService.getById('dashboard_stats', 'global');
    if (data == null) return _emptyStats;
    return DashboardStatsModel.fromMap(data);
  }
}
