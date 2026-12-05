import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/lab/lab_repository.dart';
import 'package:medicare_app/features/lab/models/lab.dart';
import 'package:provider/provider.dart';

Future<bool> showBookLabTest(
  BuildContext context, {
  LabTest? test,
  int? patientId,
  String? patientName,
}) async {
  final booked = await showDialog<bool>(
    context: context,
    builder: (_) => _BookLabTestDialog(
      test: test,
      patientId: patientId,
      patientName: patientName,
    ),
  );
  return booked ?? false;
}

class _BookLabTestDialog extends StatefulWidget {
  const _BookLabTestDialog({this.test, this.patientId, this.patientName});

  final LabTest? test;
  final int? patientId;
  final String? patientName;

  @override
  State<_BookLabTestDialog> createState() => _BookLabTestDialogState();
}

class _BookLabTestDialogState extends State<_BookLabTestDialog> {
  late final _repo = context.read<LabRepository>();
  final _today = dateOnly(DateTime.now());
  late DateTime _date = _today;
  late LabTest? _selected = widget.test;
  List<LabTest>? _tests;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.test == null) _loadTests();
  }

  Future<void> _loadTests() async {
    try {
      final page = await _repo.tests();
      if (mounted) setState(() => _tests = page.content);
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _book() async {
    final test = _selected;
    if (test == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repo.book(test.id, _date, patientId: widget.patientId);
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final test = widget.test;
    return AlertDialog(
      title: const Text('Book lab test'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.patientName != null) ...[
              Text('For ${widget.patientName}'),
              const SizedBox(height: 12),
            ],
            if (test != null) ...[
              Text(test.name, style: theme.textTheme.titleMedium),
              Text(
                '${money(test.price)}  ·  report in ${test.turnaroundHours} h',
                style: theme.textTheme.bodySmall,
              ),
            ] else if (_tests == null && _error == null)
              const LinearProgressIndicator()
            else if (_tests != null)
              DropdownButtonFormField<LabTest>(
                initialValue: _selected,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Test'),
                items: [
                  for (final t in _tests!)
                    DropdownMenuItem(
                      value: t,
                      child: Text('${t.name}  ·  ${money(t.price)}'),
                    ),
                ],
                onChanged: (t) => setState(() => _selected = t),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickDate,
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text('Sample date: ${dayLabel(_date)}'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving || _selected == null ? null : _book,
          child: const Text('Book'),
        ),
      ],
    );
  }
}
