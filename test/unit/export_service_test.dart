import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/services/export_service.dart';

void main() {
  group('ExportService', () {
    test('createPdfBytes converts int list into Uint8List', () {
      final service = ExportService();
      final bytes = service.createPdfBytes([1, 2, 3, 4]);
      expect(bytes, isA<Uint8List>());
      expect(bytes, [1, 2, 3, 4]);
    });
  });
}
