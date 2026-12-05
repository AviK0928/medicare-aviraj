import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';

class PatientInfo {
  PatientInfo.fromJson(Map<String, dynamic> j)
    : age = j['age'] as int?,
      gender = j['gender'] as String?,
      bloodGroup = j['bloodGroup'] as String?,
      address = j['address'] as String?,
      allergies = j['allergies'] as String?,
      emergencyContact = j['emergencyContact'] as String?;

  final int? age;
  final String? gender;
  final String? bloodGroup;
  final String? address;
  final String? allergies;
  final String? emergencyContact;

  String get summary =>
      [if (age != null) '$age yrs', ?gender, ?bloodGroup].join('  ·  ');
}

class DoctorInfo {
  DoctorInfo.fromJson(Map<String, dynamic> j)
    : specialization = j['specialization'] as String,
      qualifications = j['qualifications'] as String?,
      experienceYears = j['experienceYears'] as int,
      consultationFee = (j['consultationFee'] as num).toDouble(),
      bio = j['bio'] as String?,
      timings = Timings.fromJson(j['timings'] as Map<String, dynamic>),
      available = j['available'] as bool;

  final String specialization;
  final String? qualifications;
  final int experienceYears;
  final double consultationFee;
  final String? bio;
  final Timings timings;
  final bool available;
}

class UserDetails {
  UserDetails.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      name = j['name'] as String,
      email = j['email'] as String,
      phone = j['phone'] as String? ?? '',
      role = Role.values.byName((j['role'] as String).toLowerCase()),
      active = j['active'] as bool? ?? true,
      createdAt = j['createdAt'] == null
          ? null
          : DateTime.parse(j['createdAt'] as String),
      patient = j['patient'] == null
          ? null
          : PatientInfo.fromJson(j['patient'] as Map<String, dynamic>),
      doctor = j['doctor'] == null
          ? null
          : DoctorInfo.fromJson(j['doctor'] as Map<String, dynamic>);

  final int id;
  final String name;
  final String email;
  final String phone;
  final Role role;
  final bool active;
  final DateTime? createdAt;
  final PatientInfo? patient;
  final DoctorInfo? doctor;
}
