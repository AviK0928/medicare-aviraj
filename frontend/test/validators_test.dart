import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/utils/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email('priya@medicare.in'), isNull);
    expect(Validators.email('priya@'), isNotNull);
  });

  test('password needs 6 characters', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('phone matches the backend rule', () {
    expect(Validators.phone('9876543210'), isNull);
    expect(Validators.phone('5876543210'), isNotNull);
    expect(Validators.phone('98765'), isNotNull);
  });
}
