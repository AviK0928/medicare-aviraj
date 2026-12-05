import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/appointments/widgets/slot_picker.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';
import 'package:provider/provider.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({
    super.key,
    required this.doctorId,
    this.basePath = '/patient/doctors',
  });

  final int doctorId;
  final String basePath;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  late final _doctors = context.read<DoctorRepository>();
  late final _appointments = context.read<AppointmentRepository>();
  final _reason = TextEditingController();
  DoctorProfile? _profile;
  String? _error;
  DateTime? _date;
  String? _time;
  int _reloadCount = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final profile = await _doctors.byId(widget.doctorId);
      if (mounted) setState(() => _profile = profile);
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _book() async {
    final doctor = _profile!.card;
    final date = _date!;
    final time = _time!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm appointment'),
        content: Text(
          '${doctor.name}\n'
          '${dayLabel(date)} at ${timeLabel(time)}\n'
          'Consultation fee: ${money(doctor.consultationFee)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _appointments.book(
        doctorId: doctor.id,
        date: date,
        slotTime: time,
        reason: _reason.text.trim(),
      );
      if (!mounted) return;
      showToast(
        context,
        'Appointment booked for ${dayLabel(date)} at ${timeLabel(time)}',
      );
      context.go('/patient/appointments');
    } on ApiError catch (e) {
      if (!mounted) return;
      final conflict = e.status == 409;
      showToast(
        context,
        conflict ? '${e.message}. Please pick another slot.' : e.message,
        error: true,
      );
      if (conflict) {
        setState(() {
          _time = null;
          _reloadCount++;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final Widget body;
    if (_error != null) {
      body = ErrorView(message: _error!, onRetry: _load);
    } else if (profile == null) {
      body = const LoadingView();
    } else {
      body = _form(context, profile);
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextButton.icon(
              onPressed: () =>
                  context.go('${widget.basePath}/${widget.doctorId}'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to profile'),
            ),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  Widget _form(BuildContext context, DoctorProfile p) {
    final c = p.card;
    final date = _date;
    final time = _time;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(c.initial)),
                    title: Text(c.name),
                    subtitle: Text(
                      '${c.specialization}  ·  ${money(c.consultationFee)}',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SlotPicker(
                      doctorId: c.id,
                      timings: p.timings,
                      reloadCount: _reloadCount,
                      onChanged: (d, t) => setState(() {
                        _date = d;
                        _time = t;
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _reason,
                  maxLength: 200,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Reason for visit (optional)',
                  ),
                ),
                const SizedBox(height: 8),
                if (date != null && time != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${dayLabel(date)} at ${timeLabel(time)}  ·  '
                      '${money(c.consultationFee)}',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton(
                  onPressed: time == null || _busy ? null : _book,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Book appointment'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
