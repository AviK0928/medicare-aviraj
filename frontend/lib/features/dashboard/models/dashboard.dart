import 'package:medicare_app/features/appointments/models/appointment.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';

int _int(Object? v) => (v as num?)?.toInt() ?? 0;
double _num(Object? v) => (v as num?)?.toDouble() ?? 0;
List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) f) => [
  for (final e in (v as List?) ?? const []) f(e as Map<String, dynamic>),
];

class DayCount {
  DayCount(this.date, this.count);
  factory DayCount.fromJson(Map<String, dynamic> j) =>
      DayCount(DateTime.parse(j['date'] as String), _int(j['count']));
  final DateTime date;
  final int count;
}

class DayAmount {
  DayAmount(this.date, this.amount);
  factory DayAmount.fromJson(Map<String, dynamic> j) =>
      DayAmount(DateTime.parse(j['date'] as String), _num(j['amount']));
  final DateTime date;
  final double amount;
}

class LabelValue {
  LabelValue(this.label, this.value);
  factory LabelValue.fromJson(Map<String, dynamic> j) =>
      LabelValue(j['label'] as String, _int(j['value']));
  final String label;
  final int value;
}

class RecentUser {
  RecentUser(this.name, this.email, this.createdAt);
  factory RecentUser.fromJson(Map<String, dynamic> j) => RecentUser(
    j['name'] as String,
    j['email'] as String,
    DateTime.parse(j['createdAt'] as String),
  );
  final String name;
  final String email;
  final DateTime createdAt;
}

class PatientDashboard {
  PatientDashboard.fromJson(Map<String, dynamic> j)
    : upcomingAppointments = _int(j['upcomingAppointments']),
      activePrescriptions = _int(j['activePrescriptions']),
      labReportsReady = _int(j['labReportsReady']),
      medicineSpendThisMonth = _num(j['medicineSpendThisMonth']),
      notifications = _int(j['notifications']),
      nextAppointment = j['nextAppointment'] == null
          ? null
          : Appointment.fromJson(j['nextAppointment'] as Map<String, dynamic>),
      recentVisits = _list(j['recentVisits'], Appointment.fromJson);

  final int upcomingAppointments;
  final int activePrescriptions;
  final int labReportsReady;
  final double medicineSpendThisMonth;
  final int notifications;
  final Appointment? nextAppointment;
  final List<Appointment> recentVisits;
}

class DoctorDashboard {
  DoctorDashboard.fromJson(Map<String, dynamic> j)
    : todayTotal = _int(j['todayTotal']),
      todayPending = _int(j['todayPending']),
      todayCompleted = _int(j['todayCompleted']),
      todayNoShow = _int(j['todayNoShow']),
      totalPatients = _int(j['totalPatients']),
      prescriptionsThisMonth = _int(j['prescriptionsThisMonth']),
      nextPatient = j['nextPatient'] == null
          ? null
          : QueueItem.fromJson(j['nextPatient'] as Map<String, dynamic>),
      last7Days = _list(j['last7Days'], DayCount.fromJson);

  final int todayTotal;
  final int todayPending;
  final int todayCompleted;
  final int todayNoShow;
  final int totalPatients;
  final int prescriptionsThisMonth;
  final QueueItem? nextPatient;
  final List<DayCount> last7Days;
}

class PharmacistDashboard {
  PharmacistDashboard.fromJson(Map<String, dynamic> j)
    : lowStock = _int(j['lowStock']),
      outOfStock = _int(j['outOfStock']),
      expired = _int(j['expired']),
      pendingOrders = _int(j['pendingOrders']),
      ordersToday = _int(j['ordersToday']),
      revenueThisMonth = _num(j['revenueThisMonth']),
      lowStockMedicines = _list(j['lowStockMedicines'], Medicine.fromJson);

  final int lowStock;
  final int outOfStock;
  final int expired;
  final int pendingOrders;
  final int ordersToday;
  final double revenueThisMonth;
  final List<Medicine> lowStockMedicines;
}

class AdminDashboard {
  AdminDashboard.fromJson(Map<String, dynamic> j)
    : totalPatients = _int(j['totalPatients']),
      totalDoctors = _int(j['totalDoctors']),
      departments = _int(j['departments']),
      totalAppointments = _int(j['totalAppointments']),
      todaysAppointments = _int(j['todaysAppointments']),
      revenue = _num(j['revenue']),
      appointmentsLast7Days = _list(
        j['appointmentsLast7Days'],
        DayCount.fromJson,
      ),
      patientsByDepartment = _list(
        j['patientsByDepartment'],
        LabelValue.fromJson,
      ),
      revenueLast7Days = _list(j['revenueLast7Days'], DayAmount.fromJson),
      latestAppointments = _list(j['latestAppointments'], Appointment.fromJson),
      lowStockMedicines = _list(j['lowStockMedicines'], Medicine.fromJson),
      recentRegistrations = _list(
        j['recentRegistrations'],
        RecentUser.fromJson,
      );

  final int totalPatients;
  final int totalDoctors;
  final int departments;
  final int totalAppointments;
  final int todaysAppointments;
  final double revenue;
  final List<DayCount> appointmentsLast7Days;
  final List<LabelValue> patientsByDepartment;
  final List<DayAmount> revenueLast7Days;
  final List<Appointment> latestAppointments;
  final List<Medicine> lowStockMedicines;
  final List<RecentUser> recentRegistrations;
}
