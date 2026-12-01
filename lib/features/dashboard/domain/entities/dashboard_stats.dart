class SalesPoint {
  final String date;
  final double amount;

  const SalesPoint({required this.date, required this.amount});
}

class DashboardStats {
  final int purchaseOrderCount;
  final int customerCount;
  final int invoiceCount;
  final int supplierCount;
  final double grossRevenue;
  final double netMarginPercent;
  final List<SalesPoint> salesSeries;

  const DashboardStats({
    required this.purchaseOrderCount,
    required this.customerCount,
    required this.invoiceCount,
    required this.supplierCount,
    required this.grossRevenue,
    required this.netMarginPercent,
    required this.salesSeries,
  });
}
