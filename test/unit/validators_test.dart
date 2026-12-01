import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_management_system/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('required validates empty and non-empty values', () {
      expect(Validators.required('', 'Name'), 'Name is required');
      expect(Validators.required('   ', 'Name'), 'Name is required');
      expect(Validators.required('Drill', 'Name'), isNull);
    });

    test('email validates format', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('invalid'), 'Enter a valid email address');
      expect(Validators.email('admin@stockforge.io'), isNull);
    });

    test('password validates minimum length', () {
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('12345'), 'Password must be at least 6 characters');
      expect(Validators.password('123456'), isNull);
    });

    test('number and positiveNumber validate numeric inputs', () {
      expect(Validators.number('abc', 'Qty'), 'Enter a valid number');
      expect(Validators.number('0', 'Qty'), isNull);
      expect(Validators.positiveNumber('0', 'Price'), 'Enter a valid number greater than 0');
      expect(Validators.positiveNumber('-5', 'Price'), 'Enter a valid number greater than 0');
      expect(Validators.positiveNumber('19.99', 'Price'), isNull);
    });

    test('phone and pincode validate length', () {
      expect(Validators.phone('123'), 'Enter a valid phone number');
      expect(Validators.phone('+1 (555) 123-4567'), isNull);
      expect(Validators.pincode('12'), 'Enter a valid pincode/ZIP');
      expect(Validators.pincode('60601'), isNull);
    });
  });
}
