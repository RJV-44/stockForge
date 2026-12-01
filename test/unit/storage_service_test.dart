import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/services/storage_service.dart';

void main() {
  group('InMemoryStorageService', () {
    test('stores, retrieves, removes, and clears values', () async {
      final storage = InMemoryStorageService();
      expect(await storage.getString('key'), isNull);

      await storage.setString('key', 'value');
      expect(await storage.getString('key'), 'value');

      await storage.remove('key');
      expect(await storage.getString('key'), isNull);

      await storage.setString('a', '1');
      await storage.setString('b', '2');
      await storage.clear();
      expect(await storage.getString('a'), isNull);
      expect(await storage.getString('b'), isNull);
    });
  });
}
