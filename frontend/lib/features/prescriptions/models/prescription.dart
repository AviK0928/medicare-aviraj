class PrescriptionSummary {
  PrescriptionSummary({
    required this.id,
    required this.appointmentId,
    required this.visitDate,
    required this.doctorName,
    required this.specialization,
    required this.patientName,
    required this.itemCount,
  });

  factory PrescriptionSummary.fromJson(Map<String, dynamic> json) =>
      PrescriptionSummary(
        id: json['id'] as int,
        appointmentId: json['appointmentId'] as int,
        visitDate: DateTime.parse(json['visitDate'] as String),
        doctorName: json['doctorName'] as String,
        specialization: json['specialization'] as String,
        patientName: json['patientName'] as String,
        itemCount: json['itemCount'] as int,
      );

  final int id;
  final int appointmentId;
  final DateTime visitDate;
  final String doctorName;
  final String specialization;
  final String patientName;
  final int itemCount;
}

class RxItem {
  RxItem({
    required this.medicineId,
    required this.medicineName,
    required this.price,
    required this.orderable,
    required this.dose,
    required this.frequency,
    required this.duration,
    required this.quantity,
  });

  factory RxItem.fromJson(Map<String, dynamic> json) => RxItem(
    medicineId: json['medicineId'] as int,
    medicineName: json['medicineName'] as String,
    price: (json['price'] as num).toDouble(),
    orderable: json['orderable'] as bool,
    dose: json['dose'] as String,
    frequency: json['frequency'] as String,
    duration: json['duration'] as String,
    quantity: json['quantity'] as int,
  );

  final int medicineId;
  final String medicineName;
  final double price;
  final bool orderable;
  final String dose;
  final String frequency;
  final String duration;
  final int quantity;
}

class Prescription {
  Prescription({
    required this.id,
    required this.appointmentId,
    required this.visitDate,
    required this.notes,
    required this.doctorName,
    required this.specialization,
    required this.qualifications,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.items,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctor'] as Map<String, dynamic>;
    final patient = json['patient'] as Map<String, dynamic>;
    return Prescription(
      id: json['id'] as int,
      appointmentId: json['appointmentId'] as int,
      visitDate: DateTime.parse(json['visitDate'] as String),
      notes: json['notes'] as String? ?? '',
      doctorName: doctor['name'] as String,
      specialization: doctor['specialization'] as String,
      qualifications: doctor['qualifications'] as String? ?? '',
      patientId: patient['id'] as int,
      patientName: patient['name'] as String,
      patientAge: patient['age'] as int?,
      patientGender: patient['gender'] as String? ?? '',
      items: [
        for (final e in json['items'] as List)
          RxItem.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  final int id;
  final int appointmentId;
  final DateTime visitDate;
  final String notes;
  final String doctorName;
  final String specialization;
  final String qualifications;
  final int patientId;
  final String patientName;
  final int? patientAge;
  final String patientGender;
  final List<RxItem> items;

  String get patientDetails => [
    if (patientAge != null) '$patientAge yrs',
    if (patientGender.isNotEmpty) patientGender,
  ].join('  ·  ');
}
