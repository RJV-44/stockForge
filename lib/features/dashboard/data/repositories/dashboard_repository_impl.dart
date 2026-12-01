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
    return _firestoreService
        .collection('dashboard_stats')
        .doc('global')
        .snapshots()
        .map((doc) {
          final data = doc.data();
          if (!doc.exists || data == null) return _emptyStats;
          return DashboardStatsModel.fromMap(data);
        });
  }

  @override
  Future<DashboardStats> getSummary() async {
    final doc = await _firestoreService
        .collection('dashboard_stats')
        .doc('global')
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) return _emptyStats;
    return DashboardStatsModel.fromMap(data);
  }
}
