import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/pharmacy/cart_provider.dart';
import 'package:medicare_app/features/pharmacy/medicine_repository.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';
import 'package:medicare_app/features/pharmacy/models/order.dart';
import 'package:medicare_app/features/pharmacy/order_repository.dart';
import 'package:medicare_app/features/pharmacy/widgets/order_tile.dart';
import 'package:medicare_app/features/pharmacy/widgets/qty_stepper.dart';
import 'package:medicare_app/features/pharmacy/widgets/stock_badge.dart';
import 'package:provider/provider.dart';

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key, this.initialTab = 'medicines'});

  final String initialTab;

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  late final _medRepo = context.read<MedicineRepository>();
  late final _orderRepo = context.read<OrderRepository>();
  late String _tab = widget.initialTab == 'orders' ? 'orders' : 'medicines';
  final _search = TextEditingController();
  String _category = '';
  List<String> _categories = [];
  late final _medicines = PagedController<Medicine>(
    (page) => _medRepo.search(
      q: _search.text.trim(),
      category: _category,
      page: page,
    ),
  );
  late final _orders = PagedController<Order>(
    (page) => _orderRepo.list(page: page),
  );

  @override
  void initState() {
    super.initState();
    _medicines.reload();
    _orders.reload();
    _loadCategories();
  }

  @override
  void dispose() {
    _medicines.dispose();
    _orders.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await _medRepo.categories();
      if (mounted) setState(() => _categories = list);
    } on ApiError {
      return;
    }
  }

  Future<void> _cancelOrder(Order o) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancel order #${o.id}?',
      message: 'Your order of ${money(o.totalAmount)} will be cancelled.',
      confirmLabel: 'Cancel order',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _orderRepo.setStatus(o.id, OrderStatus.cancelled);
      if (!mounted) return;
      showToast(context, 'Order #${o.id} cancelled');
      _orders.reload();
      _medicines.reload();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  Widget _bar(CartProvider cart) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'medicines', label: Text('Medicines')),
            ButtonSegment(value: 'orders', label: Text('My orders')),
          ],
          selected: {_tab},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        FilledButton.tonalIcon(
          onPressed: () => context.push('/patient/pharmacy/cart'),
          icon: const Icon(Icons.shopping_cart_outlined),
          label: Text(
            cart.isEmpty
                ? 'Cart'
                : 'Cart (${cart.count})  ·  ${money(cart.total)}',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final bar = _bar(cart);

    if (_tab == 'orders') {
      return PagedListView<Order>(
        controller: _orders,
        header: [bar, const SizedBox(height: 16)],
        emptyIcon: Icons.shopping_bag_outlined,
        emptyMessage: 'No orders yet',
        itemBuilder: (context, o) => OrderTile(
          order: o,
          actions: [
            if (o.status == OrderStatus.pending)
              TextButton(
                onPressed: () => _cancelOrder(o),
                child: const Text('Cancel order'),
              ),
          ],
        ),
      );
    }

    return PagedListView<Medicine>(
      controller: _medicines,
      header: [
        bar,
        const SizedBox(height: 16),
        TextField(
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'Search medicines',
            prefixIcon: Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _medicines.reload(),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in ['', ..._categories])
              ChoiceChip(
                label: Text(c.isEmpty ? 'All' : c),
                selected: _category == c,
                onSelected: (_) {
                  setState(() => _category = c);
                  _medicines.reload();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.medication_outlined,
      emptyMessage: 'No medicines found',
      itemBuilder: (context, m) => _medicineTile(cart, m),
    );
  }

  Widget _medicineTile(CartProvider cart, Medicine m) {
    final theme = Theme.of(context);
    final qty = cart.qtyOf(m.id);
    final Widget control;
    if (!m.orderable) {
      control = const OutlinedButton(
        onPressed: null,
        child: Text('Unavailable'),
      );
    } else if (qty == 0) {
      control = FilledButton.tonal(
        onPressed: () => cart.add(m.id, m.name, m.price),
        child: const Text('Add'),
      );
    } else {
      control = QtyStepper(qty: qty, onChanged: (n) => cart.setQty(m.id, n));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(m.name, style: theme.textTheme.titleMedium),
                      ),
                      const SizedBox(width: 8),
                      StockBadge(medicine: m),
                    ],
                  ),
                  Text(
                    '${m.category}  ·  ${money(m.price)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (m.description.isNotEmpty)
                    Text(
                      m.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            control,
          ],
        ),
      ),
    );
  }
}
