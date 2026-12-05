import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:medicare_app/features/prescriptions/widgets/medicine_picker_dialog.dart';
import 'package:provider/provider.dart';

class PrescriptionEditorScreen extends StatefulWidget {
  const PrescriptionEditorScreen({
    super.key,
    required this.appointmentId,
    this.subtitle,
  });

  final int appointmentId;
  final String? subtitle;

  @override
  State<PrescriptionEditorScreen> createState() =>
      _PrescriptionEditorScreenState();
}

class _ItemRow {
  _ItemRow({
    required this.medicineId,
    required this.medicineName,
    String dose = '',
    String frequency = '',
    String duration = '',
    int quantity = 1,
  }) : dose = TextEditingController(text: dose),
       frequency = TextEditingController(text: frequency),
       duration = TextEditingController(text: duration),
       quantity = TextEditingController(text: '$quantity');

  final int medicineId;
  final String medicineName;
  final TextEditingController dose;
  final TextEditingController frequency;
  final TextEditingController duration;
  final TextEditingController quantity;

  Map<String, dynamic> toJson() => {
    'medicineId': medicineId,
    'dose': dose.text.trim(),
    'frequency': frequency.text.trim(),
    'duration': duration.text.trim(),
    'quantity': int.parse(quantity.text.trim()),
  };

  void dispose() {
    dose.dispose();
    frequency.dispose();
    duration.dispose();
    quantity.dispose();
  }
}

class _PrescriptionEditorScreenState extends State<PrescriptionEditorScreen> {
  late final _repo = context.read<PrescriptionRepository>();
  final _form = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final List<_ItemRow> _rows = [];
  Prescription? _existing;
  bool _loading = true;
  String? _loadError;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final rx = await _repo.forAppointment(widget.appointmentId);
      if (!mounted) return;
      setState(() {
        _existing = rx;
        _loading = false;
        if (rx != null) {
          _notes.text = rx.notes;
          for (final r in _rows) {
            r.dispose();
          }
          _rows
            ..clear()
            ..addAll([
              for (final i in rx.items)
                _ItemRow(
                  medicineId: i.medicineId,
                  medicineName: i.medicineName,
                  dose: i.dose,
                  frequency: i.frequency,
                  duration: i.duration,
                  quantity: i.quantity,
                ),
            ]);
        }
      });
    } on ApiError catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e.message;
        });
      }
    }
  }

  Future<void> _add() async {
    final m = await pickMedicine(
      context,
      added: {for (final r in _rows) r.medicineId},
    );
    if (m == null || !mounted) return;
    setState(() {
      _saveError = null;
      _rows.add(_ItemRow(medicineId: m.id, medicineName: m.name));
    });
  }

  void _remove(_ItemRow row) {
    setState(() => _rows.remove(row));
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Future<void> _save() async {
    if (_rows.isEmpty) {
      setState(() => _saveError = 'Add at least one medicine');
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final notes = _notes.text.trim();
    final items = [for (final r in _rows) r.toJson()];
    final existing = _existing;
    try {
      if (existing == null) {
        await _repo.create(widget.appointmentId, notes, items);
      } else {
        await _repo.update(existing.id, notes, items);
      }
      if (!mounted) return;
      showToast(
        context,
        existing == null ? 'Prescription saved' : 'Prescription updated',
      );
      if (context.canPop()) {
        context.pop();
      } else {
        await _load();
        if (mounted) setState(() => _saving = false);
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = e.fieldErrors.isEmpty
            ? e.message
            : e.fieldErrors.values.first;
      });
    }
  }

  String get _subtitle {
    final rx = _existing;
    if (rx != null) return '${rx.patientName}  ·  ${fullDate(rx.visitDate)}';
    return widget.subtitle ?? 'Appointment #${widget.appointmentId}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_loadError != null) {
      return ErrorView(message: _loadError!, onRetry: _load);
    }
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 900) / 2);
        return Form(
          key: _form,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: side, vertical: 16),
            children: [
              Text(
                _existing == null ? 'New prescription' : 'Edit prescription',
                style: text.headlineSmall,
              ),
              Text(_subtitle, style: text.bodyMedium),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Medicines', style: text.titleMedium)),
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _add,
                    icon: const Icon(Icons.add),
                    label: const Text('Add medicine'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_rows.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No medicines added yet',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              for (final row in _rows) _rowCard(row),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 4,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Advice / notes',
                  alignLabelWithHint: true,
                ),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 8),
                FormErrorBanner(_saveError!),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save prescription'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _rowCard(_ItemRow row) {
    return Card(
      key: ValueKey(row.medicineId),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.medicineName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: _saving ? null : () => _remove(row),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _field(row.dose, 'Dose', '1 tablet'),
                _field(row.frequency, 'Frequency', 'Twice daily'),
                _field(row.duration, 'Duration', '5 days'),
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: row.quantity,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Qty'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 1 || n > 100) return '1 to 100';
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String hint) {
    return SizedBox(
      width: 200,
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(labelText: label, hintText: hint),
        validator: (v) {
          final s = v?.trim() ?? '';
          if (s.isEmpty) return 'Required';
          if (s.length > 50) return 'Max 50 characters';
          return null;
        },
      ),
    );
  }
}
