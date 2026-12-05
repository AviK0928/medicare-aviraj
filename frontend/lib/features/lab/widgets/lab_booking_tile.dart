import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/lab/models/lab.dart';

class LabProgress extends StatelessWidget {
  const LabProgress({super.key, required this.status});

  final LabStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final on = theme.colorScheme.primary;
    final off = theme.colorScheme.outlineVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in LabStatus.values.indexed) ...[
          if (i > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  height: 2,
                  color: s.index <= status.index ? on : off,
                ),
              ),
            ),
          Column(
            children: [
              Icon(
                s.index <= status.index
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 22,
                color: s.index <= status.index ? on : off,
              ),
              const SizedBox(height: 4),
              Text(s.label, style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ],
    );
  }
}

class LabBookingTile extends StatelessWidget {
  const LabBookingTile({
    super.key,
    required this.booking,
    this.showPatient = false,
    this.actions = const [],
  });

  final LabBooking booking;
  final bool showPatient;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = booking;
    final meta = [
      if (showPatient) b.patientName,
      'Booked for ${fullDate(b.bookingDate)}',
      if (b.sampleCollectedOn != null)
        'Sample collected ${fullDate(b.sampleCollectedOn!)}',
      if (b.reportReadyOn != null) 'Report ${fullDate(b.reportReadyOn!)}',
      if (b.orderedBy != null) 'Ordered by ${b.orderedBy}',
    ].join('  ·  ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(b.testName, style: theme.textTheme.titleMedium),
                ),
                Text(money(b.price)),
              ],
            ),
            Text(meta, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            LabProgress(status: b.status),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(spacing: 8, runSpacing: 8, children: actions),
              ),
          ],
        ),
      ),
    );
  }
}
