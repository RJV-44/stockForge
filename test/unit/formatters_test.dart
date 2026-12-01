import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('formatDate formats YYYY-MM-DD', () {
      expect(Formatters.formatDate(DateTime(2026, 3, 9)), '2026-03-09');
    });

    test('formatCurrency supports USD, INR, EUR, and GBP', () {
      expect(Formatters.formatCurrency(125.5), '\$125.50');
      expect(Formatters.formatCurrency(125.5, currency: 'INR'), '₹125.50');
      expect(Formatters.formatCurrency(125.5, currency: 'EUR'), '€125.50');
      expect(Formatters.formatCurrency(125.5, currency: 'GBP'), '£125.50');
    });

    test('formatQuantity appends unit', () {
      expect(Formatters.formatQuantity(15), '15 pcs');
      expect(Formatters.formatQuantity(8, 'coils'), '8 coils');
    });
  });
}
