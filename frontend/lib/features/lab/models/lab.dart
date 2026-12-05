enum LabStatus {
  booked('BOOKED', 'Booked'),
  sampleCollected('SAMPLE_COLLECTED', 'Sample collected'),
  reportReady('REPORT_READY', 'Report ready');

  const LabStatus(this.api, this.label);
  final String api;
  final String label;

  LabStatus? get next => index + 1 < values.length ? values[index + 1] : null;

  static LabStatus parse(String value) =>
      values.firstWhere((s) => s.api == value);
}

class LabTest {
  LabTest({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.turnaroundHours,
  });

  factory LabTest.fromJson(Map<String, dynamic> json) => LabTest(
    id: json['id'] as int,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    price: (json['price'] as num).toDouble(),
    turnaroundHours: json['turnaroundHours'] as int,
  );

  final int id;
  final String name;
  final String description;
  final double price;
  final int turnaroundHours;
}

class LabBooking {
  LabBooking({
    required this.id,
    required this.testName,
    required this.price,
    required this.bookingDate,
    required this.status,
    required this.sampleCollectedOn,
    required this.reportReadyOn,
    required this.patientName,
    required this.orderedBy,
  });

  factory LabBooking.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) {
      final v = json[key] as String?;
      return v == null ? null : DateTime.parse(v);
    }

    return LabBooking(
      id: json['id'] as int,
      testName: json['testName'] as String,
      price: (json['price'] as num).toDouble(),
      bookingDate: DateTime.parse(json['bookingDate'] as String),
      status: LabStatus.parse(json['status'] as String),
      sampleCollectedOn: date('sampleCollectedOn'),
      reportReadyOn: date('reportReadyOn'),
      patientName: json['patientName'] as String,
      orderedBy: json['orderedBy'] as String?,
    );
  }

  final int id;
  final String testName;
  final double price;
  final DateTime bookingDate;
  final LabStatus status;
  final DateTime? sampleCollectedOn;
  final DateTime? reportReadyOn;
  final String patientName;
  final String? orderedBy;
}

class LabReport {
  LabReport({
    required this.bookingId,
    required this.testName,
    required this.testDescription,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.orderedBy,
    required this.sampleDate,
    required this.reportDate,
    required this.remarks,
  });

  factory LabReport.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) {
      final v = json[key] as String?;
      return v == null ? null : DateTime.parse(v);
    }

    return LabReport(
      bookingId: json['bookingId'] as int,
      testName: json['testName'] as String,
      testDescription: json['testDescription'] as String? ?? '',
      patientName: json['patientName'] as String,
      age: json['age'] as int?,
      gender: json['gender'] as String? ?? '',
      orderedBy: json['orderedBy'] as String?,
      sampleDate: date('sampleDate'),
      reportDate: date('reportDate'),
      remarks: json['remarks'] as String? ?? '',
    );
  }

  final int bookingId;
  final String testName;
  final String testDescription;
  final String patientName;
  final int? age;
  final String gender;
  final String? orderedBy;
  final DateTime? sampleDate;
  final DateTime? reportDate;
  final String remarks;
}
