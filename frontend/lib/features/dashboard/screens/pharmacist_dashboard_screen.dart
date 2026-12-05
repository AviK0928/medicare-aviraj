import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/async_view.dart';
import 'package:medicare_app/features/dashboard/dashboard_repository.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';
import 'package:medicare_app/features/dashboard/widgets/dashboard_parts.dart';
import 'package:medicare_app/features/pharmacy/widgets/stock_badge.dart';
import 'package:provider/provider.dart';

class PharmacistDashboardScreen extends StatelessWidget {
  const PharmacistDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DashboardRepository>();
    return AsyncView<PharmacistDashboard>(
      load: repo.pharmacist,
      builder: (context, d, reload) {
        final theme = Theme.of(context);
        final error = theme.colorScheme.error;
        return DashboardList(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pharmacy overview',
                    style: theme.textTheme.headlineSmall,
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
                  label: 'Low stock',
                  value: '${d.lowStock}',
                  icon: Icons.inventory_2_outlined,
                  color: Colors.orange.shade800,
                  onTap: () => context.go('/pharmacy/medicines'),
                ),
                KpiCard(
                  label: 'Out of stock',
                  value: '${d.outOfStock}',
                  icon: Icons.remove_shopping_cart_outlined,
                  color: error,
                ),
                KpiCard(
                  label: 'Expired',
                  value: '${d.expired}',
                  icon: Icons.event_busy_outlined,
                  color: error,
                ),
                KpiCard(
                  label: 'Pending orders',
                  value: '${d.pendingOrders}',
                  icon: Icons.pending_actions_outlined,
                  onTap: () => context.go('/pharmacy/orders'),
                ),
                KpiCard(
                  label: 'Orders today',
                  value: '${d.ordersToday}',
                  icon: Icons.shopping_bag_outlined,
                ),
                KpiCard(
                  label: 'Revenue this month',
                  value: money(d.revenueThisMonth),
                  icon: Icons.payments_outlined,
                  color: Colors.green.shade700,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TableCard(
              title: 'Low-stock medicines',
              columns: const ['Medicine', 'Category', 'Stock', ''],
              emptyMessage: 'All medicines are well stocked',
              rows: [
                for (final m in d.lowStockMedicines)
                  [
                    Text(m.name),
                    Text(m.category),
                    Text('${m.stock}'),
                    StockBadge(medicine: m),
                  ],
              ],
            ),
          ],
        );
      },
    );
  }
}
