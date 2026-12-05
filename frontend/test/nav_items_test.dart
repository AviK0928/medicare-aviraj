import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';

void main() {
  final items = navItemsFor(Role.patient);

  test('dashboard is selected for the role home', () {
    expect(selectedNavIndex(items, '/patient'), 0);
  });

  test('nested paths select their section', () {
    expect(selectedNavIndex(items, '/patient/doctors'), 1);
    expect(selectedNavIndex(items, '/patient/doctors/3'), 1);
    expect(selectedNavIndex(items, '/patient/profile'), 6);
  });
}
