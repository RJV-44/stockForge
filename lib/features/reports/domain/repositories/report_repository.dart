import '../entities/invoice.dart';
import '../entities/report_summary.dart';

abstract class ReportRepository {
  Stream<List<Invoice>> watchInvoices();
  Future<void> markInvoicePaid(String id);
  Future<ReportSummary> getReportSummary(String reportType);
}
