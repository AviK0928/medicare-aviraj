import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';

void main() {
  test('parses a doctor profile from the backend shape', () {
    final p = DoctorProfile.fromJson({
      'id': 1,
      'name': 'Dr. Arjun Rao',
      'specialization': 'Cardiologist',
      'qualifications': 'MBBS, MD',
      'experienceYears': 15,
      'rating': 4.7,
      'consultationFee': 800.00,
      'bio': 'Bio',
      'timings': {
        'days': ['MON', 'WED'],
        'start': '10:00',
        'end': '17:00',
        'slotMinutes': 30,
      },
      'reviewCount': 2,
      'nextSlot': '2026-12-05T10:30',
    });

    expect(p.card.initial, 'A');
    expect(p.card.nextSlot, DateTime(2026, 12, 5, 10, 30));
    expect(p.timings.worksOn(DateTime(2026, 12, 7)), isTrue);
    expect(p.timings.worksOn(DateTime(2026, 12, 8)), isFalse);
  });

  test('formats money and slot times', () {
    expect(money(800.0), '₹800');
    expect(timeLabel('14:30'), '2:30 PM');
  });
}
