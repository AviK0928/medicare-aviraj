import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/async_view.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';
import 'package:medicare_app/features/appointments/widgets/appointment_tile.dart';
import 'package:medicare_app/features/appointments/widgets/reschedule_dialog.dart';
import 'package:medicare_app/features/dashboard/dashboard_repository.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';
import 'package:medicare_app/features/dashboard/widgets/dashboard_parts.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:provider/provider.dart';

class PatientDashboardScreen extends StatelessWidget {
  const PatientDashboardScreen({super.key});

  Future<void> _reschedule(
    BuildContext context,
    Appointment a,
    Future<void> Function() reload,
  ) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => RescheduleDialog(appointment: a),
    );
    if (done == true && context.mounted) {
      showToast(context, 'Appointment rescheduled');
      await reload();
    }
  }

  Future<void> _cancel(
    BuildContext context,
    Appointment a,
    Future<void> Function() reload,
  ) async {
    final repo = context.read<AppointmentRepository>();
    final ok = await confirmDialog(
      context,
      title: 'Cancel appointment?',
      message:
          'Your appointment with ${a.doctorName} on ${dayLabel(a.date)} '
          'at ${timeLabel(a.slotTime)} will be cancelled.',
      confirmLabel: 'Cancel appointment',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await repo.cancel(a.id);
      if (!context.mounted) return;
      showToast(context, 'Appointment cancelled');
      await reload();
    } on ApiError catch (e) {
      if (context.mounted) showToast(context, e.message, error: true);
    }
  }

  Future<void> _openVisit(BuildContext context, Appointment a) async {
    final repo = context.read<PrescriptionRepository>();
    try {
      final rx = await repo.forAppointment(a.id);
      if (!context.mounted) return;
      if (rx == null) {
        showToast(context, 'No prescription for this visit');
      } else {
        context.push('/patient/prescriptions/${rx.id}');
      }
    } on ApiError catch (e) {
      if (context.mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DashboardRepository>();
    final name = context.read<AuthProvider>().user!.name.split(' ').first;
    return AsyncView<PatientDashboard>(
      load: repo.patient,
      builder: (context, d, reload) {
        final theme = Theme.of(context);
        final next = d.nextAppointment;
        return DashboardList(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name',
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(fullDate(DateTime.now())),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => context.go('/patient/lab'),
                  icon: Badge(
                    isLabelVisible: d.notifications > 0,
                    label: Text('${d.notifications}'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: reload,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 16),
            KpiGrid(
              children: [
                KpiCard(
                  label: 'Upcoming appointments',
                  value: '${d.upcomingAppointments}',
                  icon: Icons.event_outlined,
                  onTap: () => context.go('/patient/appointments'),
                ),
                KpiCard(
                  label: 'Active prescriptions',
                  value: '${d.activePrescriptions}',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.go('/patient/prescriptions'),
                ),
                KpiCard(
                  label: 'Lab reports ready',
                  value: '${d.labReportsReady}',
                  icon: Icons.science_outlined,
                  onTap: () => context.go('/patient/lab'),
                ),
                KpiCard(
                  label: 'Medicine spend this month',
                  value: money(d.medicineSpendThisMonth),
                  icon: Icons.payments_outlined,
                  onTap: () => context.go('/patient/pharmacy?tab=orders'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Next appointment', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (next == null)
              Card(
                child: ListTile(
                  title: const Text('No upcoming appointments'),
                  trailing: FilledButton(
                    onPressed: () => context.go('/patient/doctors'),
                    child: const Text('Find a doctor'),
                  ),
                ),
              )
            else
              AppointmentTile(
                appointment: next,
                viewer: Role.patient,
                actions: [
                  if (next.startsAt.isAfter(DateTime.now())) ...[
                    OutlinedButton(
                      onPressed: () => _reschedule(context, next, reload),
                      child: const Text('Reschedule'),
                    ),
                    TextButton(
                      onPressed: () => _cancel(context, next, reload),
                      child: const Text('Cancel'),
                    ),
                  ],
                  TextButton(
                    onPressed: () => context.go('/patient/appointments'),
                    child: const Text('View all'),
                  ),
                ],
              ),
            const SizedBox(height: 24),
            Text('Quick actions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/patient/doctors'),
                  icon: const Icon(Icons.event_available),
                  label: const Text('Book appointment'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/patient/pharmacy'),
                  icon: const Icon(Icons.local_pharmacy_outlined),
                  label: const Text('Order medicine'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/patient/lab'),
                  icon: const Icon(Icons.science_outlined),
                  label: const Text('Book lab test'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/patient/lab'),
                  icon: const Icon(Icons.download),
                  label: const Text('Download report'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: 'Recent visits',
              child: d.recentVisits.isEmpty
                  ? const Text('No visits yet')
                  : Column(
                      children: [
                        for (final v in d.recentVisits)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(v.doctorName),
                            subtitle: Text(
                              [
                                fullDate(v.date),
                                if (v.reason.isNotEmpty) v.reason,
                              ].join('  ·  '),
                            ),
                            trailing: StatusChip(
                              label: v.status.label,
                              color: appointmentStatusColor(
                                v.status,
                                theme.colorScheme,
                              ),
                            ),
                            onTap: v.status == AppointmentStatus.completed
                                ? () => _openVisit(context, v)
                                : null,
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
