import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';
import 'package:medicare_app/features/appointments/widgets/appointment_tile.dart';
import 'package:medicare_app/features/appointments/widgets/reschedule_dialog.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:provider/provider.dart';
import 'package:medicare_app/features/doctors/widgets/review_dialog.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final _repo = context.read<AppointmentRepository>();
  late final _rxRepo = context.read<PrescriptionRepository>();
  late final _role = context.read<AuthProvider>().user!.role;
  late final _base = navItemsFor(_role).first.path;
  final _search = TextEditingController();
  String _scope = 'upcoming';
  late final _list = PagedController<Appointment>(
    (page) => _repo.list(
      scope: _scope,
      status: _scope == 'upcoming' ? AppointmentStatus.confirmed : null,
      q: _search.text.trim(),
      page: page,
    ),
  );

  @override
  void initState() {
    super.initState();
    _list.reload();
  }

  @override
  void dispose() {
    _list.dispose();
    _search.dispose();
    super.dispose();
  }

  bool _canChange(Appointment a) =>
      _role != Role.doctor &&
      a.status == AppointmentStatus.confirmed &&
      a.startsAt.isAfter(DateTime.now());

  Future<void> _cancel(Appointment a) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancel appointment?',
      message:
          '${_role == Role.patient ? 'Your' : "${a.patientName}'s"} '
          'appointment with ${a.doctorName} on ${dayLabel(a.date)} '
          'at ${timeLabel(a.slotTime)} will be cancelled.',
      confirmLabel: 'Cancel appointment',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _repo.cancel(a.id);
      if (!mounted) return;
      showToast(context, 'Appointment cancelled');
      _list.reload();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  Future<void> _reschedule(Appointment a) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => RescheduleDialog(appointment: a),
    );
    if (done == true && mounted) {
      showToast(context, 'Appointment rescheduled');
      _list.reload();
    }
  }

  Future<void> _rate(Appointment a) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) =>
          ReviewDialog(doctorId: a.doctorId, doctorName: a.doctorName),
    );
    if (done == true && mounted) {
      showToast(context, 'Thanks for your review');
      _list.reload();
    }
  }

  Future<void> _openRx(Appointment a) async {
    if (_role != Role.patient) {
      context.push(
        '$_base/appointments/${a.id}/prescription',
        extra:
            '${a.patientName}  ·  ${dayLabel(a.date)}, '
            '${timeLabel(a.slotTime)}',
      );
      return;
    }
    try {
      final rx = await _rxRepo.forAppointment(a.id);
      if (!mounted) return;
      if (rx == null) {
        showToast(context, 'No prescription for this visit yet');
        return;
      }
      context.push('/patient/prescriptions/${rx.id}');
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patient = _role == Role.patient;
    return PagedListView<Appointment>(
      controller: _list,
      header: [
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'upcoming', label: Text('Upcoming')),
              ButtonSegment(value: 'past', label: Text('Past')),
              ButtonSegment(value: 'all', label: Text('All')),
            ],
            selected: {_scope},
            showSelectedIcon: false,
            onSelectionChanged: (s) {
              setState(() => _scope = s.first);
              _list.reload();
            },
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: patient ? 'Search by doctor' : 'Search by patient',
            prefixIcon: const Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _list.reload(),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.event_busy,
      emptyMessage: _scope == 'upcoming'
          ? 'No upcoming appointments'
          : 'No appointments found',
      emptyAction: patient && _scope == 'upcoming'
          ? FilledButton(
              onPressed: () => context.go('/patient/doctors'),
              child: const Text('Find a doctor'),
            )
          : null,
      itemBuilder: (context, a) => AppointmentTile(
        appointment: a,
        viewer: _role,
        actions: [
          if (_canChange(a)) ...[
            OutlinedButton(
              onPressed: () => _reschedule(a),
              child: const Text('Reschedule'),
            ),
            TextButton(
              onPressed: () => _cancel(a),
              child: const Text('Cancel'),
            ),
          ],
          if (a.status == AppointmentStatus.completed)
            OutlinedButton.icon(
              onPressed: () => _openRx(a),
              icon: const Icon(Icons.medication_outlined),
              label: Text(patient ? 'View prescription' : 'Prescription'),
            ),
          if (patient && a.status == AppointmentStatus.completed && !a.reviewed)
            OutlinedButton.icon(
              onPressed: () => _rate(a),
              icon: const Icon(Icons.star_outline),
              label: const Text('Rate this doctor'),
            ),
        ],
      ),
    );
  }
}
