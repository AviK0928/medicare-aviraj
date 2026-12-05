import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';

class DoctorFiltersSheet extends StatefulWidget {
  const DoctorFiltersSheet({super.key, required this.query});

  final DoctorQuery query;

  @override
  State<DoctorFiltersSheet> createState() => _DoctorFiltersSheetState();
}

class _DoctorFiltersSheetState extends State<DoctorFiltersSheet> {
  static const _maxFee = 2000.0;

  late RangeValues _fee = RangeValues(
    widget.query.minFee?.toDouble() ?? 0,
    widget.query.maxFee?.toDouble() ?? _maxFee,
  );
  late double? _minRating = widget.query.minRating;
  late int? _minExp = widget.query.minExp;
  late String? _available = widget.query.available;

  void _apply() {
    widget.query
      ..minFee = _fee.start > 0 ? _fee.start.round() : null
      ..maxFee = _fee.end < _maxFee ? _fee.end.round() : null
      ..minRating = _minRating
      ..minExp = _minExp
      ..available = _available;
    Navigator.pop(context, true);
  }

  void _reset() {
    setState(() {
      _fee = const RangeValues(0, _maxFee);
      _minRating = null;
      _minExp = null;
      _available = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final feeTo = _fee.end >= _maxFee ? '${money(_maxFee)}+' : money(_fee.end);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filters', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('Consultation fee: ${money(_fee.start)} – $feeTo'),
            RangeSlider(
              values: _fee,
              max: _maxFee,
              divisions: 20,
              onChanged: (v) => setState(() => _fee = v),
            ),
            _Choices<double>(
              label: 'Minimum rating',
              options: const {'Any': null, '3+': 3, '4+': 4, '4.5+': 4.5},
              selected: _minRating,
              onSelected: (v) => setState(() => _minRating = v),
            ),
            _Choices<int>(
              label: 'Experience',
              options: const {
                'Any': null,
                '5+ yrs': 5,
                '10+ yrs': 10,
                '15+ yrs': 15,
              },
              selected: _minExp,
              onSelected: (v) => setState(() => _minExp = v),
            ),
            _Choices<String>(
              label: 'Availability',
              options: const {
                'Any': null,
                'Today': 'today',
                'Tomorrow': 'tomorrow',
              },
              selected: _available,
              onSelected: (v) => setState(() => _available = v),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                TextButton(onPressed: _reset, child: const Text('Reset')),
                const Spacer(),
                FilledButton(onPressed: _apply, child: const Text('Apply')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final Map<String, T?> options;
  final T? selected;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                ChoiceChip(
                  label: Text(key),
                  selected: selected == value,
                  onSelected: (_) => onSelected(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
