import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/pharmacy/cart_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('adds, updates and totals lines', () async {
    final cart = CartProvider();
    await cart.bind(1);
    cart.add(10, 'Amlodipine 5mg', 55);
    cart.add(10, 'Amlodipine 5mg', 55);
    cart.add(2, 'Cetirizine 10mg', 25);
    expect(cart.count, 3);
    expect(cart.total, 135);
    cart.setQty(2, 0);
    expect(cart.lines.single.medicineId, 10);
  });

  test('keeps a separate saved cart per user', () async {
    final cart = CartProvider();
    await cart.bind(1);
    cart.replaceWith([
      CartLine(medicineId: 9, name: 'Atorvastatin 10mg', price: 110, qty: 3),
    ], prescriptionId: 1);
    await Future<void>.delayed(Duration.zero);
    await cart.bind(2);
    expect(cart.isEmpty, isTrue);
    await cart.bind(1);
    expect(cart.count, 3);
    expect(cart.prescriptionId, 1);
  });
}
