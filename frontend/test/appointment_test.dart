import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';

void main() {
  test('parses an appointment and its start time', () {
    final a = Appointment.fromJson({
      'id': 20,
      'date': '2026-12-06',
      'slotTime': '11:30',
      'status': 'NO_SHOW',
      'reason': null,
      'doctorId': 1,
      'doctorName': 'Dr. Arjun Rao',
      'specialization': 'Cardiologist',
      'consultationFee': 800.0,
      'patientId': 1,
      'patientName': 'Priya Sharma',
    });

    expect(a.status, AppointmentStatus.noShow);
    expect(a.status.label, 'No-show');
    expect(a.reason, '');
    expect(a.startsAt, DateTime(2026, 12, 6, 11, 30));
  });
}
