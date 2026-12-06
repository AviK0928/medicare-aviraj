enum AppointmentStatus {
  confirmed('CONFIRMED', 'Confirmed'),
  completed('COMPLETED', 'Completed'),
  cancelled('CANCELLED', 'Cancelled'),
  noShow('NO_SHOW', 'No-show');

  const AppointmentStatus(this.api, this.label);
  final String api;
  final String label;

  static AppointmentStatus parse(String value) =>
      values.firstWhere((s) => s.api == value);
}

class Appointment {
  Appointment({
    required this.id,
    required this.date,
    required this.slotTime,
    required this.status,
    required this.reason,
    required this.doctorId,
    required this.doctorName,
    required this.specialization,
    required this.consultationFee,
    required this.patientId,
    required this.patientName,
    this.reviewed = false,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'] as int,
    date: DateTime.parse(json['date'] as String),
    slotTime: (json['slotTime'] as String).substring(0, 5),
    status: AppointmentStatus.parse(json['status'] as String),
    reason: json['reason'] as String? ?? '',
    doctorId: json['doctorId'] as int,
    doctorName: json['doctorName'] as String,
    specialization: json['specialization'] as String,
    consultationFee: (json['consultationFee'] as num).toDouble(),
    patientId: json['patientId'] as int,
    patientName: json['patientName'] as String,
    reviewed: json['reviewed'] as bool? ?? false,
  );

  final int id;
  final DateTime date;
  final String slotTime;
  final AppointmentStatus status;
  final String reason;
  final int doctorId;
  final String doctorName;
  final String specialization;
  final double consultationFee;
  final int patientId;
  final String patientName;
  final bool reviewed;

  DateTime get startsAt {
    final parts = slotTime.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}

class QueueItem {
  QueueItem({
    required this.id,
    required this.slotTime,
    required this.status,
    required this.reason,
    required this.patientId,
    required this.patientName,
    required this.age,
    required this.gender,
  });

  factory QueueItem.fromJson(Map<String, dynamic> json) => QueueItem(
    id: json['id'] as int,
    slotTime: (json['slotTime'] as String).substring(0, 5),
    status: AppointmentStatus.parse(json['status'] as String),
    reason: json['reason'] as String? ?? '',
    patientId: json['patientId'] as int,
    patientName: json['patientName'] as String,
    age: json['age'] as int?,
    gender: json['gender'] as String? ?? '',
  );

  final int id;
  final String slotTime;
  final AppointmentStatus status;
  final String reason;
  final int patientId;
  final String patientName;
  final int? age;
  final String gender;

  String get details {
    final g = gender.isEmpty
        ? ''
        : gender[0].toUpperCase() + gender.substring(1).toLowerCase();
    return [if (age != null) '$age yrs', if (g.isNotEmpty) g].join('  ·  ');
  }
}
