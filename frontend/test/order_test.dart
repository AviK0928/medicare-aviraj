import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/pharmacy/models/order.dart';

void main() {
  test('parses an order with its lines', () {
    final o = Order.fromJson({
      'id': 2,
      'status': 'PENDING',
      'totalAmount': 110.00,
      'createdAt': '2026-11-30T12:27:47.35557',
      'prescriptionId': null,
      'patientId': 3,
      'patientName': 'Ananya Singh',
      'items': [
        {
          'medicineId': 14,
          'medicineName': 'Clotrimazole Cream',
          'qty': 1,
          'price': 85.00,
          'lineTotal': 85.00,
        },
      ],
    });

    expect(o.status, OrderStatus.pending);
    expect(o.prescriptionId, isNull);
    expect(o.totalAmount, 110.0);
    expect(o.items.single.medicineName, 'Clotrimazole Cream');
  });
}
