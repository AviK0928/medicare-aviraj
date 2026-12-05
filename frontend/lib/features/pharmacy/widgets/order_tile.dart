import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/pharmacy/models/order.dart';

Color orderStatusColor(OrderStatus s, ColorScheme scheme) {
  return switch (s) {
    OrderStatus.pending => Colors.orange.shade800,
    OrderStatus.delivered => Colors.green.shade700,
    OrderStatus.cancelled => scheme.error,
  };
}

class OrderTile extends StatelessWidget {
  const OrderTile({
    super.key,
    required this.order,
    this.showPatient = false,
    this.actions = const [],
  });

  final Order order;
  final bool showPatient;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = order;
    final meta = [
      if (showPatient) o.patientName,
      slotLabel(o.createdAt),
      if (o.prescriptionId != null) 'Rx #${o.prescriptionId}',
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
                  child: Text(
                    'Order #${o.id}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                StatusChip(
                  label: o.status.label,
                  color: orderStatusColor(o.status, theme.colorScheme),
                ),
              ],
            ),
            Text(meta, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text('${i.qty} × ${i.medicineName}')),
                    Text(money(i.lineTotal)),
                  ],
                ),
              ),
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Total', style: theme.textTheme.titleSmall),
                ),
                Text(money(o.totalAmount), style: theme.textTheme.titleSmall),
              ],
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: actions),
              ),
          ],
        ),
      ),
    );
  }
}
