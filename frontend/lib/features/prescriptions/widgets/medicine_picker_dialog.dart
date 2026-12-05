import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/pharmacy/medicine_repository.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';
import 'package:medicare_app/features/pharmacy/widgets/stock_badge.dart';
import 'package:provider/provider.dart';

Future<Medicine?> pickMedicine(
  BuildContext context, {
  Set<int> added = const {},
}) {
  return showDialog<Medicine>(
    context: context,
    builder: (_) => _MedicinePicker(added: added),
  );
}

class _MedicinePicker extends StatefulWidget {
  const _MedicinePicker({required this.added});

  final Set<int> added;

  @override
  State<_MedicinePicker> createState() => _MedicinePickerState();
}

class _MedicinePickerState extends State<_MedicinePicker> {
  late final _repo = context.read<MedicineRepository>();
  final _search = TextEditingController();
  Timer? _debounce;
  List<Medicine>? _items;
  String? _error;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _load() async {
    final seq = ++_seq;
    try {
      final page = await _repo.search(q: _search.text.trim());
      if (mounted && seq == _seq) {
        setState(() {
          _items = page.content;
          _error = null;
        });
      }
    } on ApiError catch (e) {
      if (mounted && seq == _seq) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add medicine',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                autofocus: true,
                onChanged: _onChanged,
                decoration: const InputDecoration(
                  hintText: 'Search by name',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(child: _list()),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list() {
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    final items = _items;
    if (items == null) {
      return const Padding(padding: EdgeInsets.all(32), child: LoadingView());
    }
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text('No medicines found', textAlign: TextAlign.center),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (context, i) {
        final m = items[i];
        final added = widget.added.contains(m.id);
        return ListTile(
          enabled: !added,
          title: Text(m.name),
          subtitle: Text('${m.category}  ·  ${money(m.price)}'),
          trailing: added ? const Text('Added') : StockBadge(medicine: m),
          onTap: () => Navigator.pop(context, m),
        );
      },
    );
  }
}
