import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';

Color appointmentStatusColor(AppointmentStatus s, ColorScheme scheme) {
  return switch (s) {
    AppointmentStatus.confirmed => scheme.primary,
    AppointmentStatus.completed => Colors.green.shade700,
    AppointmentStatus.cancelled => scheme.error,
    AppointmentStatus.noShow => Colors.orange.shade800,
  };
}

class AppointmentTile extends StatelessWidget {
  const AppointmentTile({
    super.key,
    required this.appointment,
    required this.viewer,
    this.actions = const [],
  });

  final Appointment appointment;
  final Role viewer;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = appointment;
    final title = viewer == Role.patient ? a.doctorName : a.patientName;
    final subtitle = switch (viewer) {
      Role.patient => '${a.specialization}  ·  ${money(a.consultationFee)}',
      Role.admin => 'with ${a.doctorName} (${a.specialization})',
      _ => 'Consultation  ·  ${money(a.consultationFee)}',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateBlock(appointment: a),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                      StatusChip(
                        label: a.status.label,
                        color: appointmentStatusColor(
                          a.status,
                          theme.colorScheme,
                        ),
                      ),
                    ],
                  ),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                  if (a.reason.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Reason: ${a.reason}'),
                    ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = appointment.date;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onPrimaryContainer,
    );
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(DateFormat('EEE').format(d), style: small),
          Text(
            '${d.day}',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(DateFormat('MMM').format(d), style: small),
          const SizedBox(height: 4),
          Text(timeLabel(appointment.slotTime), style: small),
        ],
      ),
    );
  }
}
