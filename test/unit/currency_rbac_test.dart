import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/services/currency_service.dart';
import 'package:hardware_management_system/core/services/rbac_service.dart';
import 'package:hardware_management_system/core/services/storage_service.dart';

void main() {
  group('CurrencyService', () {
    test('loads persisted currency and formats values', () async {
      final storage = InMemoryStorageService();
      await storage.setString(CurrencyService.storageKey, 'INR');

      final service = CurrencyService(storageService: storage);
      await service.load();

      expect(service.currencyCode, 'INR');
      expect(service.symbol, '₹');
      expect(service.format(42), '₹42.00');

      await service.setCurrency('EUR');
      expect(service.currencyCode, 'EUR');
      expect(await storage.getString(CurrencyService.storageKey), 'EUR');
    });
  });

  group('RbacService', () {
    test('evaluates role permissions and resets cleanly', () {
      final rbac = RbacService();
      rbac.setPermissions(
        role: 'Manager',
        permissions: const {'manageProducts': true, 'manageUsers': false},
      );

      expect(rbac.isLoaded, isTrue);
      expect(rbac.role, 'Manager');
      expect(rbac.can('manageProducts'), isTrue);
      expect(rbac.can('manageUsers'), isFalse);
      expect(rbac.can('unknown'), isFalse);

      rbac.reset();
      expect(rbac.isLoaded, isFalse);
      expect(rbac.role, 'Staff');
      expect(rbac.can('manageProducts'), isFalse);
    });
  });
}
