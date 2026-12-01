import '../../domain/entities/dashboard_stats.dart';

class DashboardStatsModel extends DashboardStats {
  const DashboardStatsModel({
    required super.purchaseOrderCount,
    required super.customerCount,
    required super.invoiceCount,
    required super.supplierCount,
    required super.grossRevenue,
    required super.netMarginPercent,
    required super.salesSeries,
  });

  factory DashboardStatsModel.fromMap(Map<String, dynamic> map) {
    final rawSeries = map['salesSeries'] as List<dynamic>? ?? const [];
    final series = rawSeries
        .whereType<Map>()
        .map(
          (item) => SalesPoint(
            date: (item['date'] ?? '').toString(),
            amount: (item['amount'] as num?)?.toDouble() ?? 0.0,
          ),
        )
        .toList();

    return DashboardStatsModel(
      purchaseOrderCount: (map['purchaseOrderCount'] as num?)?.toInt() ?? 0,
      customerCount: (map['customerCount'] as num?)?.toInt() ?? 0,
      invoiceCount: (map['invoiceCount'] as num?)?.toInt() ?? 0,
      supplierCount: (map['supplierCount'] as num?)?.toInt() ?? 0,
      grossRevenue: (map['grossRevenue'] as num?)?.toDouble() ?? 0.0,
      netMarginPercent: (map['netMarginPercent'] as num?)?.toDouble() ?? 0.0,
      salesSeries: series,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'purchaseOrderCount': purchaseOrderCount,
      'customerCount': customerCount,
      'invoiceCount': invoiceCount,
      'supplierCount': supplierCount,
      'grossRevenue': grossRevenue,
      'netMarginPercent': netMarginPercent,
      'salesSeries': salesSeries
          .map((point) => {'date': point.date, 'amount': point.amount})
          .toList(),
    };
  }
}
