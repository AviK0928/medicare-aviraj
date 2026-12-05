import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/pharmacy/models/order.dart';
import 'package:medicare_app/features/pharmacy/order_repository.dart';
import 'package:medicare_app/features/pharmacy/widgets/order_tile.dart';
import 'package:provider/provider.dart';

const _filters = {
  'pending': OrderStatus.pending,
  'delivered': OrderStatus.delivered,
  'cancelled': OrderStatus.cancelled,
  'all': null,
};

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  late final _repo = context.read<OrderRepository>();
  final _search = TextEditingController();
  String _filter = 'pending';
  final Set<int> _busy = {};
  late final _list = PagedController<Order>(
    (page) => _repo.list(
      status: _filters[_filter],
      q: _search.text.trim(),
      page: page,
    ),
  );

  @override
  void initState() {
    super.initState();
    _list.reload();
  }

  @override
  void dispose() {
    _list.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _setStatus(Order o, OrderStatus target) async {
    final cancelling = target == OrderStatus.cancelled;
    if (cancelling) {
      final ok = await confirmDialog(
        context,
        title: 'Cancel order #${o.id}?',
        message:
            "${o.patientName}'s order of ${money(o.totalAmount)} will be "
            'cancelled and its stock restored.',
        confirmLabel: 'Cancel order',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy.add(o.id));
    try {
      await _repo.setStatus(o.id, target);
      if (!mounted) return;
      showToast(
        context,
        cancelling ? 'Order #${o.id} cancelled' : 'Order #${o.id} delivered',
      );
      _list.reload();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(o.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PagedListView<Order>(
      controller: _list,
      header: [
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'pending', label: Text('Pending')),
              ButtonSegment(value: 'delivered', label: Text('Delivered')),
              ButtonSegment(value: 'cancelled', label: Text('Cancelled')),
              ButtonSegment(value: 'all', label: Text('All')),
            ],
            selected: {_filter},
            showSelectedIcon: false,
            onSelectionChanged: (s) {
              setState(() => _filter = s.first);
              _list.reload();
            },
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'Search by patient or medicine',
            prefixIcon: Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _list.reload(),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.shopping_bag_outlined,
      emptyMessage: _filter == 'pending'
          ? 'No pending orders'
          : 'No orders found',
      itemBuilder: (context, o) {
        final busy = _busy.contains(o.id);
        return OrderTile(
          order: o,
          showPatient: true,
          actions: [
            if (o.status == OrderStatus.pending) ...[
              FilledButton.icon(
                onPressed: busy
                    ? null
                    : () => _setStatus(o, OrderStatus.delivered),
                icon: const Icon(Icons.check),
                label: const Text('Mark delivered'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => _setStatus(o, OrderStatus.cancelled),
                child: const Text('Cancel'),
              ),
            ],
          ],
        );
      },
    );
  }
}
