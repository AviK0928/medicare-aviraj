import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/features/users/models/user_details.dart';
import 'package:medicare_app/features/users/widgets/doctor_fields.dart';
import 'package:medicare_app/features/users/widgets/patient_fields.dart';

void main() {
  final doctorJson = {
    'id': 2,
    'name': 'Dr. Arjun Rao',
    'email': 'arjun@medicare.in',
    'phone': '9876500001',
    'role': 'DOCTOR',
    'active': true,
    'createdAt': '2026-12-05T10:00:00',
    'doctor': {
      'doctorId': 1,
      'specialization': 'Cardiologist',
      'experienceYears': 12,
      'consultationFee': 800.00,
      'timings': {
        'days': ['MON', 'SUN'],
        'start': '10:00',
        'end': '17:00',
        'slotMinutes': 30,
      },
      'available': true,
    },
  };

  test('parses a doctor and sends days in week order', () {
    final u = UserDetails.fromJson(doctorJson);
    expect(u.role, Role.doctor);
    final c = DoctorFieldsController(u.doctor)..days.add('WED');
    final json = c.toJson();
    expect(c.fee.text, '800');
    expect((json['timings'] as Map)['days'], ['MON', 'WED', 'SUN']);
    expect(c.validate(), isNull);
  });

  test('rejects timings that cannot fit a slot', () {
    final c = DoctorFieldsController(UserDetails.fromJson(doctorJson).doctor)
      ..end = '10:15';
    expect(c.validate(), 'Working hours must fit at least one slot');
    c.end = '09:00';
    expect(c.validate(), 'Start time must be before end time');
  });

  test('patient fields omit empty optional values', () {
    final json = PatientFieldsController().toJson();
    expect(json.containsKey('age'), isFalse);
    expect(json.containsKey('emergencyContact'), isFalse);
  });
}
