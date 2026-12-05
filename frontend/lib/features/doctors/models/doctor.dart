const _dayCodes = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

class DoctorCard {
  DoctorCard({
    required this.id,
    required this.name,
    required this.specialization,
    required this.experienceYears,
    required this.rating,
    required this.consultationFee,
    required this.nextSlot,
  });

  factory DoctorCard.fromJson(Map<String, dynamic> json) => DoctorCard(
    id: json['id'] as int,
    name: json['name'] as String,
    specialization: json['specialization'] as String,
    experienceYears: json['experienceYears'] as int,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    consultationFee: (json['consultationFee'] as num).toDouble(),
    nextSlot: json['nextSlot'] == null
        ? null
        : DateTime.parse(json['nextSlot'] as String),
  );

  final int id;
  final String name;
  final String specialization;
  final int experienceYears;
  final double rating;
  final double consultationFee;
  final DateTime? nextSlot;

  String get initial {
    final parts = name.replaceFirst('Dr. ', '').split(' ');
    return parts.first.isEmpty ? '?' : parts.first[0];
  }
}

class Timings {
  Timings({
    required this.days,
    required this.start,
    required this.end,
    required this.slotMinutes,
  });

  factory Timings.fromJson(Map<String, dynamic> json) => Timings(
    days: List<String>.from(json['days'] as List),
    start: json['start'] as String,
    end: json['end'] as String,
    slotMinutes: json['slotMinutes'] as int,
  );

  final List<String> days;
  final String start;
  final String end;
  final int slotMinutes;

  bool worksOn(DateTime date) => days.contains(_dayCodes[date.weekday - 1]);
}

class DoctorProfile {
  DoctorProfile({
    required this.card,
    required this.qualifications,
    required this.bio,
    required this.timings,
    required this.reviewCount,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) => DoctorProfile(
    card: DoctorCard.fromJson(json),
    qualifications: json['qualifications'] as String? ?? '',
    bio: json['bio'] as String? ?? '',
    timings: Timings.fromJson(json['timings'] as Map<String, dynamic>),
    reviewCount: json['reviewCount'] as int,
  );

  final DoctorCard card;
  final String qualifications;
  final String bio;
  final Timings timings;
  final int reviewCount;
}

class Review {
  Review({
    required this.id,
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'] as int,
    patientName: json['patientName'] as String,
    rating: json['rating'] as int,
    comment: json['comment'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final int id;
  final String patientName;
  final int rating;
  final String comment;
  final DateTime createdAt;
}

class Slot {
  Slot({required this.time, required this.available});

  factory Slot.fromJson(Map<String, dynamic> json) =>
      Slot(time: json['time'] as String, available: json['available'] as bool);

  final String time;
  final bool available;
}

class SlotDay {
  SlotDay({required this.workingDay, required this.slots});

  factory SlotDay.fromJson(Map<String, dynamic> json) => SlotDay(
    workingDay: json['workingDay'] as bool,
    slots: [
      for (final s in json['slots'] as List)
        Slot.fromJson(s as Map<String, dynamic>),
    ],
  );

  final bool workingDay;
  final List<Slot> slots;
}
