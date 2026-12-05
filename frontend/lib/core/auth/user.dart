enum Role {
  patient('Patient'),
  doctor('Doctor'),
  pharmacist('Pharmacist'),
  admin('Admin');

  const Role(this.label);
  final String label;
}

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String? ?? '',
    role: Role.values.byName((json['role'] as String).toLowerCase()),
  );

  final int id;
  final String name;
  final String email;
  final String phone;
  final Role role;
}
