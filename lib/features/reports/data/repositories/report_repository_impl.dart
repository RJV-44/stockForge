import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/report_summary.dart';
import '../../domain/repositories/report_repository.dart';
import '../models/invoice_model.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  ReportRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<Invoice>> watchInvoices() {
    return _firestoreService
        .watch('invoices', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => InvoiceModel.fromMap(d)).toList());
  }

  @override
  Future<void> markInvoicePaid(String id) {
    return _firestoreService.update('invoices', id, {
      'status': 'Paid',
      'paidAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<ReportSummary> getReportSummary(String reportType) async {
    final statsDoc = await _firestoreService
        .collection('dashboard_stats')
        .doc('global')
        .get();
    final stats = statsDoc.data() ?? const <String, dynamic>{};

    final products = await _firestoreService.list('products', limit: 200);
    final categoryRevenue = <String, double>{};
    final categoryCounts = <String, int>{};

    for (final p in products) {
      final category = (p['category'] ?? 'Other').toString();
      final price = (p['sellingPrice'] as num?)?.toDouble() ?? 0.0;
      final stock = (p['stockQuantity'] as num?)?.toInt() ?? 0;
      categoryRevenue[category] =
          (categoryRevenue[category] ?? 0.0) + (price * stock);
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
    }

    final breakdown = categoryRevenue.entries
        .map(
          (e) => CategorySalesBreakdown(
            category: e.key,
            revenue: e.value,
            orderCount: categoryCounts[e.key] ?? 0,
          ),
        )
        .toList();

    return ReportSummary(
      reportType: reportType,
      grossRevenue: (stats['grossRevenue'] as num?)?.toDouble() ?? 0.0,
      netMarginPercent: (stats['netMarginPercent'] as num?)?.toDouble() ?? 0.0,
      categoryBreakdown: breakdown,
    );
  }
}
