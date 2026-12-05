import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';

class DoctorCardTile extends StatelessWidget {
  const DoctorCardTile({
    super.key,
    required this.doctor,
    required this.onBook,
    required this.onView,
  });

  final DoctorCard doctor;
  final VoidCallback onBook;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = doctor.nextSlot;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    doctor.initial,
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        doctor.specialization,
                        style: TextStyle(color: scheme.primary),
                      ),
                      Text(
                        '${doctor.experienceYears} yrs exp  ·  '
                        '★ ${doctor.rating.toStringAsFixed(1)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Consultation: ${money(doctor.consultationFee)}'),
            Text(
              next == null
                  ? 'No upcoming slots'
                  : 'Next slot: ${slotLabel(next)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onBook,
                    child: const Text('Book now'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onView,
                    child: const Text('View profile'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
