import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/pharmacy/cart_provider.dart';
import 'package:medicare_app/features/pharmacy/order_repository.dart';
import 'package:medicare_app/features/pharmacy/widgets/qty_stepper.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final _repo = context.read<OrderRepository>();
  bool _placing = false;
  String? _error;

  void _edit(VoidCallback change) {
    setState(() => _error = null);
    change();
  }

  Future<void> _place(CartProvider cart) async {
    setState(() {
      _placing = true;
      _error = null;
    });
    try {
      final order = await _repo.place(cart.lines, cart.prescriptionId);
      if (!mounted) return;
      cart.clear();
      showToast(
        context,
        'Order #${order.id} placed  ·  ${money(order.totalAmount)}',
      );
      context.go('/patient/pharmacy?tab=orders');
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _placing = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.isEmpty) {
      return EmptyView(
        icon: Icons.shopping_cart_outlined,
        message: 'Your cart is empty',
        action: FilledButton(
          onPressed: () => context.go('/patient/pharmacy'),
          child: const Text('Browse medicines'),
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 700) / 2);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: side, vertical: 16),
          children: [
            Text('Cart', style: text.headlineSmall),
            const SizedBox(height: 12),
            if (cart.prescriptionId != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text('For prescription #${cart.prescriptionId}'),
                  trailing: TextButton(
                    onPressed: _placing
                        ? null
                        : () => _edit(cart.unlinkPrescription),
                    child: const Text('Unlink'),
                  ),
                ),
              ),
            for (final line in cart.lines)
              Card(
                key: ValueKey(line.medicineId),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(line.name, style: text.titleMedium),
                            Text(
                              '${money(line.price)} each',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      QtyStepper(
                        qty: line.qty,
                        onChanged: (n) =>
                            _edit(() => cart.setQty(line.medicineId, n)),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          money(line.lineTotal),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        onPressed: _placing
                            ? null
                            : () => _edit(() => cart.remove(line.medicineId)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(child: Text('Total', style: text.titleMedium)),
                Text(money(cart.total), style: text.titleLarge),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              FormErrorBanner(_error!),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _placing ? null : () => _place(cart),
                child: _placing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Place order'),
              ),
            ),
          ],
        );
      },
    );
  }
}
