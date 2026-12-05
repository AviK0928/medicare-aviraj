import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';

void main() {
  test('parses a prescription detail', () {
    final rx = Prescription.fromJson({
      'id': 1,
      'appointmentId': 1,
      'visitDate': '2026-11-25',
      'notes': null,
      'createdAt': '2026-11-25T12:27:47.354706',
      'doctor': {
        'id': 1,
        'name': 'Dr. Arjun Rao',
        'specialization': 'Cardiologist',
        'qualifications': 'MBBS, MD',
      },
      'patient': {
        'id': 1,
        'name': 'Priya Sharma',
        'age': 28,
        'gender': 'Female',
      },
      'items': [
        {
          'id': 1,
          'medicineId': 9,
          'medicineName': 'Atorvastatin 10mg',
          'price': 110.00,
          'orderable': true,
          'dose': '1 tablet',
          'frequency': 'Once daily',
          'duration': '30 days',
          'quantity': 3,
        },
      ],
    });

    expect(rx.notes, '');
    expect(rx.doctorName, 'Dr. Arjun Rao');
    expect(rx.patientDetails, '28 yrs  ·  Female');
    expect(rx.items.single.price, 110.0);
    expect(rx.items.single.quantity, 3);
  });
}
