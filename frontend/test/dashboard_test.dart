import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';
import 'package:medicare_app/features/dashboard/widgets/charts.dart';

void main() {
  test('parses the admin dashboard with decimals and empty lists', () {
    final d = AdminDashboard.fromJson({
      'totalPatients': 6,
      'totalDoctors': 6,
      'departments': 6,
      'totalAppointments': 13,
      'todaysAppointments': 4,
      'revenue': 2435.00,
      'appointmentsLast7Days': [
        {'date': '2026-12-05', 'count': 4},
      ],
      'patientsByDepartment': [
        {'label': 'Cardiologist', 'value': 3},
      ],
      'revenueLast7Days': [
        {'date': '2026-12-05', 'amount': 800.00},
      ],
      'latestAppointments': [],
      'lowStockMedicines': [],
      'recentRegistrations': [],
    });

    expect(d.revenue, 2435.0);
    expect(d.appointmentsLast7Days.single.count, 4);
    expect(d.revenueLast7Days.single.amount, 800.0);
    expect(d.latestAppointments, isEmpty);
  });
  test('chart steps round to readable values', () {
    expect(niceStep(225), 250);
    expect(niceStep(1.25, integer: true), 2);
    expect(niceStep(0.5), 1);
  });
}
