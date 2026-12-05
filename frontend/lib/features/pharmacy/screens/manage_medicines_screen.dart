import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/pharmacy/medicine_repository.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';
import 'package:medicare_app/features/pharmacy/widgets/medicine_form_dialog.dart';
import 'package:medicare_app/features/pharmacy/widgets/stock_badge.dart';
import 'package:provider/provider.dart';

class ManageMedicinesScreen extends StatefulWidget {
  const ManageMedicinesScreen({super.key});

  @override
  State<ManageMedicinesScreen> createState() => _ManageMedicinesScreenState();
}

class _ManageMedicinesScreenState extends State<ManageMedicinesScreen> {
  late final _repo = context.read<MedicineRepository>();
  final _search = TextEditingController();
  bool _lowOnly = false;
  late final _list = PagedController<Medicine>(
    (page) =>
        _repo.search(q: _search.text.trim(), lowStock: _lowOnly, page: page),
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

  Future<void> _openForm([Medicine? m]) async {
    final saved = await showMedicineForm(context, medicine: m);
    if (!saved || !mounted) return;
    showToast(context, m == null ? 'Medicine added' : '${m.name} updated');
    _list.reload();
  }

  Future<void> _delete(Medicine m) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete ${m.name}?',
      message:
          'It will be removed from the catalogue and can no longer be '
          'prescribed or ordered. Past prescriptions and orders keep it.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _repo.delete(m.id);
      if (!mounted) return;
      showToast(context, '${m.name} deleted');
      _list.reload();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PagedListView<Medicine>(
      controller: _list,
      header: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  hintText: 'Search medicines',
                  prefixIcon: Icon(Icons.search),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _list.reload(),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add medicine'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(
            label: const Text('Low stock only (below 10)'),
            selected: _lowOnly,
            onSelected: (v) {
              setState(() => _lowOnly = v);
              _list.reload();
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.medication_outlined,
      emptyMessage: 'No medicines found',
      itemBuilder: (context, m) => _tile(m),
    );
  }

  Widget _tile(Medicine m) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
              '${m.category}  ·  ${money(m.price)}  ·  Stock ${m.stock}  ·  '
              'Expires ${fullDate(m.expiryDate)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openForm(m),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => _delete(m),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
