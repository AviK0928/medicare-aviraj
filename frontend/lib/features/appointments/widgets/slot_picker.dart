import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';
import 'package:provider/provider.dart';

class SlotPicker extends StatefulWidget {
  const SlotPicker({
    super.key,
    required this.doctorId,
    required this.timings,
    required this.onChanged,
    this.reloadCount = 0,
  });

  final int doctorId;
  final Timings timings;
  final void Function(DateTime date, String? time) onChanged;
  final int reloadCount;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  static const _days = 14;

  late final _repo = context.read<DoctorRepository>();
  final _today = dateOnly(DateTime.now());
  late final List<DateTime> _dates = [
    for (var i = 0; i < _days; i++) _today.add(Duration(days: i)),
  ];
  late DateTime _date = _dates.firstWhere(
    widget.timings.worksOn,
    orElse: () => _dates.first,
  );
  SlotDay? _day;
  String? _time;
  String? _error;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(SlotPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadCount != widget.reloadCount) {
      _time = null;
      _load();
    }
  }

  Future<void> _load() async {
    final seq = ++_seq;
    setState(() {
      _day = null;
      _error = null;
    });
    try {
      final day = await _repo.slots(widget.doctorId, _date);
      if (mounted && seq == _seq) setState(() => _day = day);
    } on ApiError catch (e) {
      if (mounted && seq == _seq) setState(() => _error = e.message);
    }
  }

  void _pickDate(DateTime date) {
    _date = date;
    _time = null;
    widget.onChanged(date, null);
    _load();
  }

  void _pickTime(String time) {
    setState(() => _time = time);
    widget.onChanged(_date, time);
  }

  String _dateLabel(DateTime d) {
    if (d == _today) return 'Today';
    if (d == _today.add(const Duration(days: 1))) return 'Tomorrow';
    return dayLabel(d);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Date', style: text.titleSmall),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final d in _dates)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_dateLabel(d)),
                    selected: d == _date,
                    onSelected: widget.timings.worksOn(d)
                        ? (_) => _pickDate(d)
                        : null,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Time', style: text.titleSmall),
        const SizedBox(height: 8),
        _slots(),
      ],
    );
  }

  Widget _slots() {
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);
    final day = _day;
    if (day == null) {
      return const Padding(padding: EdgeInsets.all(16), child: LoadingView());
    }
    if (!day.workingDay || !day.slots.any((s) => s.available)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No free slots on this day. Please pick another date.'),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in day.slots)
          ChoiceChip(
            label: Text(timeLabel(s.time)),
            selected: s.time == _time,
            onSelected: s.available ? (_) => _pickTime(s.time) : null,
          ),
      ],
    );
  }
}
