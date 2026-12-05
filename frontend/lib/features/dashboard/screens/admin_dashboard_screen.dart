import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/download.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/async_view.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/appointments/widgets/appointment_tile.dart';
import 'package:medicare_app/features/dashboard/dashboard_repository.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';
import 'package:medicare_app/features/dashboard/widgets/charts.dart';
import 'package:medicare_app/features/dashboard/widgets/dashboard_parts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _export(BuildContext context) async {
    final repo = context.read<DashboardRepository>();
    final today = dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: today.subtract(const Duration(days: 30)),
        end: today.add(const Duration(days: 30)),
      ),
      helpText: 'Export appointments',
      saveText: 'Export',
    );
    if (range == null || !context.mounted) return;
    try {
      final bytes = await repo.exportAppointmentsCsv(range.start, range.end);
      downloadBytes(
        bytes,
        'appointments_${apiDate(range.start)}_${apiDate(range.end)}.csv',
        mime: 'text/csv',
      );
      if (context.mounted) showToast(context, 'Appointments exported');
    } on ApiError catch (e) {
      if (context.mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DashboardRepository>();
    return AsyncView<AdminDashboard>(
      load: repo.admin,
      builder: (context, d, reload) {
        final theme = Theme.of(context);
        return DashboardList(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Hospital overview',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _export(context),
                  icon: const Icon(Icons.download),
                  label: const Text('Export CSV'),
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
                  label: 'Total patients',
                  value: '${d.totalPatients}',
                  icon: Icons.people_outline,
                  onTap: () => context.go('/admin/patients'),
                ),
                KpiCard(
                  label: 'Doctors',
                  value: '${d.totalDoctors}',
                  caption: '${d.departments} departments',
                  icon: Icons.medical_services_outlined,
                  onTap: () => context.go('/admin/doctors'),
                ),
                KpiCard(
                  label: "Today's appointments",
                  value: '${d.todaysAppointments}',
                  caption: '${d.totalAppointments} in total',
                  icon: Icons.event_outlined,
                  onTap: () => context.go('/admin/appointments'),
                ),
                KpiCard(
                  label: 'Revenue',
                  value: money(d.revenue),
                  caption: 'Completed visits + delivered orders',
                  icon: Icons.payments_outlined,
                  color: Colors.green.shade700,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TwoColumn(
              left: SectionCard(
                title: 'Appointments, last 7 days',
                child: DayBarChart(days: d.appointmentsLast7Days),
              ),
              right: SectionCard(
                title: 'Patients by department',
                child: DonutChart(data: d.patientsByDepartment),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Revenue, last 7 days',
              child: AmountLineChart(days: d.revenueLast7Days),
            ),
            const SizedBox(height: 12),
            TableCard(
              title: 'Latest appointments',
              columns: const ['Patient', 'Doctor', 'Date', 'Time', 'Status'],
              rows: [
                for (final a in d.latestAppointments)
                  [
                    Text(a.patientName),
                    Text(a.doctorName),
                    Text(fullDate(a.date)),
                    Text(timeLabel(a.slotTime)),
                    StatusChip(
                      label: a.status.label,
                      color: appointmentStatusColor(
                        a.status,
                        theme.colorScheme,
                      ),
                    ),
                  ],
              ],
            ),
            const SizedBox(height: 12),
            TwoColumn(
              left: TableCard(
                title: 'Low-stock medicines',
                columns: const ['Medicine', 'Stock', 'Expiry'],
                emptyMessage: 'All medicines are well stocked',
                rows: [
                  for (final m in d.lowStockMedicines)
                    [
                      Text(m.name),
                      Text('${m.stock}'),
                      Text(fullDate(m.expiryDate)),
                    ],
                ],
              ),
              right: TableCard(
                title: 'Recent registrations',
                columns: const ['Name', 'Email', 'Joined'],
                rows: [
                  for (final u in d.recentRegistrations)
                    [Text(u.name), Text(u.email), Text(fullDate(u.createdAt))],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
