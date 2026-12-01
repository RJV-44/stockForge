import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  Future<void> exportCsv({
    required String fileName,
    required List<List<dynamic>> rows,
  }) async {
    final csv = Csv().encode(rows);
    await SharePlus.instance.share(ShareParams(text: csv, subject: fileName));
  }

  Future<void> exportPdf({
    required String fileName,
    required String title,
    required List<List<String>> rows,
  }) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: rows.isEmpty ? null : rows.first,
            data: rows.length > 1 ? rows.skip(1).toList() : const [],
          ),
        ],
      ),
    );
    await Printing.sharePdf(bytes: await document.save(), filename: fileName);
  }

  Uint8List createPdfBytes(List<int> bytes) => Uint8List.fromList(bytes);
}
