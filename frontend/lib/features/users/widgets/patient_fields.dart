import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/features/users/models/user_details.dart';

const _genders = ['Male', 'Female', 'Other'];
const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
final _phone = RegExp(r'^[6-9][0-9]{9}$');

class PatientFieldsController {
  PatientFieldsController([PatientInfo? p])
    : age = TextEditingController(text: p?.age?.toString()),
      address = TextEditingController(text: p?.address),
      allergies = TextEditingController(text: p?.allergies),
      emergencyContact = TextEditingController(text: p?.emergencyContact),
      gender = p?.gender,
      bloodGroup = p?.bloodGroup;

  final TextEditingController age;
  final TextEditingController address;
  final TextEditingController allergies;
  final TextEditingController emergencyContact;
  String? gender;
  String? bloodGroup;

  Map<String, dynamic> toJson() {
    final contact = emergencyContact.text.trim();
    return {
      'age': ?int.tryParse(age.text.trim()),
      'gender': ?gender,
      'bloodGroup': ?bloodGroup,
      'address': address.text.trim(),
      'allergies': allergies.text.trim(),
      'emergencyContact': ?(contact.isEmpty ? null : contact),
    };
  }

  void dispose() {
    for (final c in [age, address, allergies, emergencyContact]) {
      c.dispose();
    }
  }
}

class PatientFields extends StatelessWidget {
  const PatientFields({super.key, required this.controller});

  final PatientFieldsController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: c.age,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n != null && n > 130 ? 'Enter a valid age' : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: c.gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: [
                  for (final g in _genders)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: (v) => c.gender = v,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: c.bloodGroup,
                decoration: const InputDecoration(labelText: 'Blood group'),
                items: [
                  for (final b in _bloodGroups)
                    DropdownMenuItem(value: b, child: Text(b)),
                ],
                onChanged: (v) => c.bloodGroup = v,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: c.emergencyContact,
                decoration: const InputDecoration(
                  labelText: 'Emergency contact',
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  final s = v?.trim() ?? '';
                  return s.isEmpty || _phone.hasMatch(s)
                      ? null
                      : 'Enter a valid mobile number';
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: c.address,
          maxLength: 500,
          decoration: const InputDecoration(labelText: 'Address'),
        ),
        TextFormField(
          controller: c.allergies,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Allergies',
            hintText: 'e.g. Penicillin',
          ),
        ),
      ],
    );
  }
}
