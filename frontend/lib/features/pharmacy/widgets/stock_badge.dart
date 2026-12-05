import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';

class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final m = medicine;
    final error = Theme.of(context).colorScheme.error;
    if (m.expired) return StatusChip(label: 'Expired', color: error);
    if (m.outOfStock) return StatusChip(label: 'Out of stock', color: error);
    if (m.lowStock) {
      return StatusChip(
        label: 'Low stock: ${m.stock}',
        color: Colors.orange.shade800,
      );
    }
    return const SizedBox.shrink();
  }
}
