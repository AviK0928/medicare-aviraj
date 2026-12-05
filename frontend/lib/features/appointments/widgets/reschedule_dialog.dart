import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';
import 'package:medicare_app/features/appointments/widgets/slot_picker.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';
import 'package:provider/provider.dart';

class RescheduleDialog extends StatefulWidget {
  const RescheduleDialog({super.key, required this.appointment});

  final Appointment appointment;

  @override
  State<RescheduleDialog> createState() => _RescheduleDialogState();
}

class _RescheduleDialogState extends State<RescheduleDialog> {
  late final _doctors = context.read<DoctorRepository>();
  late final _appointments = context.read<AppointmentRepository>();
  Timings? _timings;
  String? _loadError;
  String? _message;
  DateTime? _date;
  String? _time;
  int _reloadCount = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await _doctors.byId(widget.appointment.doctorId);
      if (mounted) setState(() => _timings = profile.timings);
    } on ApiError catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    }
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await _appointments.reschedule(widget.appointment.id, _date!, _time!);
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _message = e.message;
        if (e.status == 409) {
          _time = null;
          _reloadCount++;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = widget.appointment;
    final timings = _timings;
    final Widget body;
    if (_loadError != null) {
      body = Text(_loadError!);
    } else if (timings == null) {
      body = const SizedBox(height: 120, child: LoadingView());
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Currently ${dayLabel(a.date)} at ${timeLabel(a.slotTime)} '
            'with ${a.doctorName}',
          ),
          const SizedBox(height: 16),
          SlotPicker(
            doctorId: a.doctorId,
            timings: timings,
            reloadCount: _reloadCount,
            onChanged: (d, t) => setState(() {
              _date = d;
              _time = t;
              _message = null;
            }),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _message!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
        ],
      );
    }
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reschedule appointment',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Flexible(child: SingleChildScrollView(child: body)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _time == null || _busy ? null : _save,
                    child: const Text('Reschedule'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
