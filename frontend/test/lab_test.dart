import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/lab/models/lab.dart';

void main() {
  test('lab status moves one step at a time', () {
    expect(LabStatus.booked.next, LabStatus.sampleCollected);
    expect(LabStatus.sampleCollected.next, LabStatus.reportReady);
    expect(LabStatus.reportReady.next, isNull);
  });

  test('parses a booking without an ordering doctor', () {
    final b = LabBooking.fromJson({
      'id': 1,
      'labTestId': 1,
      'testName': 'Complete Blood Count (CBC)',
      'price': 300.00,
      'turnaroundHours': 24,
      'bookingDate': '2026-11-27',
      'status': 'REPORT_READY',
      'patientId': 1,
      'patientName': 'Priya Sharma',
      'orderedBy': null,
      'reportUrl': '/api/lab-bookings/1/report',
      'createdAt': '2026-12-05T12:27:47.356581',
    });

    expect(b.status, LabStatus.reportReady);
    expect(b.orderedBy, isNull);
    expect(b.price, 300.0);
  });
}
