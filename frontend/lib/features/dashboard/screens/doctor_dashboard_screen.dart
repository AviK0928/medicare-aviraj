import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/async_view.dart';
import 'package:medicare_app/features/dashboard/dashboard_repository.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';
import 'package:medicare_app/features/dashboard/widgets/charts.dart';
import 'package:medicare_app/features/dashboard/widgets/dashboard_parts.dart';
import 'package:provider/provider.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DashboardRepository>();
    final name = context.read<AuthProvider>().user!.name;
    return AsyncView<DoctorDashboard>(
      load: repo.doctor,
      builder: (context, d, reload) {
        final theme = Theme.of(context);
        final next = d.nextPatient;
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
                  label: "Today's appointments",
                  value: '${d.todayTotal}',
                  icon: Icons.event_outlined,
                  onTap: () => context.go('/doctor/queue'),
                ),
                KpiCard(
                  label: 'Waiting',
                  value: '${d.todayPending}',
                  icon: Icons.hourglass_empty,
                  onTap: () => context.go('/doctor/queue'),
                ),
                KpiCard(
                  label: 'Completed',
                  value: '${d.todayCompleted}',
                  icon: Icons.check_circle_outline,
                  color: Colors.green.shade700,
                ),
                KpiCard(
                  label: 'No-show',
                  value: '${d.todayNoShow}',
                  icon: Icons.person_off_outlined,
                  color: Colors.orange.shade800,
                ),
                KpiCard(
                  label: 'Total patients',
                  value: '${d.totalPatients}',
                  icon: Icons.people_outline,
                ),
                KpiCard(
                  label: 'Prescriptions this month',
                  value: '${d.prescriptionsThisMonth}',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.go('/doctor/prescriptions'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TwoColumn(
              left: SectionCard(
                title: 'Next patient',
                action: TextButton(
                  onPressed: () => context.go('/doctor/queue'),
                  child: const Text('Open queue'),
                ),
                child: next == null
                    ? const Text('No more patients waiting today')
                    : ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text(next.patientName[0])),
                        title: Text(next.patientName),
                        subtitle: Text(
                          [
                            timeLabel(next.slotTime),
                            if (next.details.isNotEmpty) next.details,
                            if (next.reason.isNotEmpty) next.reason,
                          ].join('  ·  '),
                        ),
                      ),
              ),
              right: SectionCard(
                title: 'Appointments, last 7 days',
                child: DayBarChart(days: d.last7Days),
              ),
            ),
          ],
        );
      },
    );
  }
}
