import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/features/pharmacy/medicine_repository.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';
import 'package:provider/provider.dart';

Future<bool> showMedicineForm(
  BuildContext context, {
  Medicine? medicine,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _MedicineForm(medicine: medicine),
  );
  return saved ?? false;
}

class _MedicineForm extends StatefulWidget {
  const _MedicineForm({this.medicine});

  final Medicine? medicine;

  @override
  State<_MedicineForm> createState() => _MedicineFormState();
}

class _MedicineFormState extends State<_MedicineForm> {
  late final _repo = context.read<MedicineRepository>();
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.medicine?.name);
  late final _category = TextEditingController(text: widget.medicine?.category);
  late final _description = TextEditingController(
    text: widget.medicine?.description,
  );
  late final _price = TextEditingController(
    text: widget.medicine?.price.toStringAsFixed(2),
  );
  late final _stock = TextEditingController(
    text: widget.medicine == null ? '' : '${widget.medicine!.stock}',
  );
  late DateTime? _expiry = widget.medicine?.expiryDate;
  late final _expiryText = TextEditingController(
    text: _expiry == null ? '' : fullDate(_expiry!),
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _name,
      _category,
      _description,
      _price,
      _stock,
      _expiryText,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? today.add(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked == null) return;
    setState(() {
      _expiry = picked;
      _expiryText.text = fullDate(picked);
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = {
      'name': _name.text.trim(),
      'category': _category.text.trim(),
      'description': _description.text.trim(),
      'price': double.parse(_price.text.trim()),
      'stock': int.parse(_stock.text.trim()),
      'expiryDate': apiDate(_expiry!),
    };
    try {
      final m = widget.medicine;
      if (m == null) {
        await _repo.create(body);
      } else {
        await _repo.update(m.id, body);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.fieldErrors.isEmpty ? e.message : e.fieldErrors.values.first;
      });
    }
  }

  String? _required(String? v, int max) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Required';
    if (s.length > max) return 'Max $max characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.medicine == null ? 'Add medicine' : 'Edit medicine',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) => _required(v, 100),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      hintText: 'e.g. Analgesic',
                    ),
                    validator: (v) => _required(v, 50),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _price,
                          decoration: const InputDecoration(
                            labelText: 'Price (₹)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          validator: (v) {
                            final p = double.tryParse(v?.trim() ?? '');
                            if (p == null) return 'Required';
                            if (p > 99999999) return 'Too large';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stock,
                          decoration: const InputDecoration(labelText: 'Stock'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null) return 'Required';
                            if (n > 1000000) return 'Too large';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _expiryText,
                    readOnly: true,
                    onTap: _pickExpiry,
                    decoration: const InputDecoration(
                      labelText: 'Expiry date',
                      suffixIcon: Icon(Icons.calendar_today, size: 18),
                    ),
                    validator: (_) =>
                        _expiry == null ? 'Pick an expiry date' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    FormErrorBanner(_error!),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
