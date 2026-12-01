class CategorySalesBreakdown {
  final String category;
  final double revenue;
  final int orderCount;

  const CategorySalesBreakdown({
    required this.category,
    required this.revenue,
    required this.orderCount,
  });
}

class ReportSummary {
  final String reportType;
  final double grossRevenue;
  final double netMarginPercent;
  final List<CategorySalesBreakdown> categoryBreakdown;

  const ReportSummary({
    required this.reportType,
    required this.grossRevenue,
    required this.netMarginPercent,
    required this.categoryBreakdown,
  });
}
