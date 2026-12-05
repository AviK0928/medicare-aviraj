import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/users/models/user_details.dart';
import 'package:provider/provider.dart';

const dayCodes = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const _slotOptions = [10, 15, 20, 30, 45, 60];

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

TimeOfDay _time(String hhmm) {
  final m = _minutes(hhmm);
  return TimeOfDay(hour: m ~/ 60, minute: m % 60);
}

String _hhmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class DoctorFieldsController {
  DoctorFieldsController([DoctorInfo? d])
    : specialization = TextEditingController(text: d?.specialization),
      qualifications = TextEditingController(text: d?.qualifications),
      experience = TextEditingController(
        text: d == null ? '' : '${d.experienceYears}',
      ),
      fee = TextEditingController(
        text: d == null
            ? ''
            : d.consultationFee.toStringAsFixed(
                d.consultationFee % 1 == 0 ? 0 : 2,
              ),
      ),
      bio = TextEditingController(text: d?.bio),
      days = d == null
          ? {'MON', 'TUE', 'WED', 'THU', 'FRI'}
          : d.timings.days.toSet(),
      start = d?.timings.start ?? '10:00',
      end = d?.timings.end ?? '17:00',
      slotMinutes = d?.timings.slotMinutes ?? 30,
      available = d?.available ?? true;

  final TextEditingController specialization;
  final TextEditingController qualifications;
  final TextEditingController experience;
  final TextEditingController fee;
  final TextEditingController bio;
  final Set<String> days;
  String start;
  String end;
  int slotMinutes;
  bool available;

  String? validate() {
    if (specialization.text.trim().isEmpty) return 'Specialization is required';
    if (days.isEmpty) return 'Pick at least one working day';
    final span = _minutes(end) - _minutes(start);
    if (span <= 0) return 'Start time must be before end time';
    if (span < slotMinutes) return 'Working hours must fit at least one slot';
    return null;
  }

  Map<String, dynamic> toJson() => {
    'specialization': specialization.text.trim(),
    'qualifications': qualifications.text.trim(),
    'experienceYears': int.parse(experience.text.trim()),
    'consultationFee': double.parse(fee.text.trim()),
    'bio': bio.text.trim(),
    'timings': {
      'days': [
        for (final d in dayCodes)
          if (days.contains(d)) d,
      ],
      'start': start,
      'end': end,
      'slotMinutes': slotMinutes,
    },
    'available': available,
  };

  void dispose() {
    for (final c in [specialization, qualifications, experience, fee, bio]) {
      c.dispose();
    }
  }
}

class DoctorFields extends StatefulWidget {
  const DoctorFields({super.key, required this.controller});

  final DoctorFieldsController controller;

  @override
  State<DoctorFields> createState() => _DoctorFieldsState();
}

class _DoctorFieldsState extends State<DoctorFields> {
  List<String> _specializations = const [];

  DoctorFieldsController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    context.read<DoctorRepository>().specializations().then((list) {
      if (mounted) setState(() => _specializations = list);
    }, onError: (_) {});
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time(isStart ? c.start : c.end),
    );
    if (picked == null) return;
    setState(() => isStart ? c.start = _hhmm(picked) : c.end = _hhmm(picked));
  }

  Widget _timeField(String label, String value, bool isStart) {
    return InkWell(
      onTap: () => _pickTime(isStart),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.schedule, size: 18),
        ),
        child: Text(_time(value).format(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slots = {..._slotOptions, c.slotMinutes}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownMenu<String>(
          controller: c.specialization,
          label: const Text('Specialization'),
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          dropdownMenuEntries: [
            for (final s in _specializations)
              DropdownMenuEntry(value: s, label: s),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: c.qualifications,
          decoration: const InputDecoration(
            labelText: 'Qualifications',
            hintText: 'e.g. MBBS, MD',
          ),
          validator: (v) =>
              (v?.trim().length ?? 0) > 200 ? 'Max 200 characters' : null,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: c.experience,
                decoration: const InputDecoration(
                  labelText: 'Experience (years)',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null) return 'Required';
                  return n > 60 ? 'Max 60' : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: c.fee,
                decoration: const InputDecoration(labelText: 'Fee (₹)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (v) {
                  final n = double.tryParse(v?.trim() ?? '');
                  if (n == null) return 'Required';
                  return n > 99999999 ? 'Too large' : null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Working days', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final d in dayCodes)
              FilterChip(
                label: Text(d[0] + d.substring(1).toLowerCase()),
                selected: c.days.contains(d),
                onSelected: (on) =>
                    setState(() => on ? c.days.add(d) : c.days.remove(d)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _timeField('Start', c.start, true)),
            const SizedBox(width: 12),
            Expanded(child: _timeField('End', c.end, false)),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: c.slotMinutes,
                decoration: const InputDecoration(labelText: 'Slot'),
                items: [
                  for (final s in slots)
                    DropdownMenuItem(value: s, child: Text('$s min')),
                ],
                onChanged: (v) => c.slotMinutes = v ?? c.slotMinutes,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: c.bio,
          maxLines: 3,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: 'Bio',
            alignLabelWithHint: true,
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Accepting appointments'),
          value: c.available,
          onChanged: (v) => setState(() => c.available = v),
        ),
      ],
    );
  }
}
