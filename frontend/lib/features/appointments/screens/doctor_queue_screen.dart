import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';
import 'package:medicare_app/features/appointments/widgets/appointment_tile.dart';
import 'package:provider/provider.dart';

class DoctorQueueScreen extends StatefulWidget {
  const DoctorQueueScreen({super.key});

  @override
  State<DoctorQueueScreen> createState() => _DoctorQueueScreenState();
}

class _DoctorQueueScreenState extends State<DoctorQueueScreen> {
  late final _repo = context.read<AppointmentRepository>();
  final _today = dateOnly(DateTime.now());
  late DateTime _date = _today;
  List<QueueItem>? _items;
  String? _error;
  int _seq = 0;
  final Set<int> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool quiet = false}) async {
    final seq = ++_seq;
    if (!quiet) {
      setState(() {
        _items = null;
        _error = null;
      });
    }
    try {
      final items = await _repo.queue(_date);
      if (mounted && seq == _seq) setState(() => _items = items);
    } on ApiError catch (e) {
      if (mounted && seq == _seq) setState(() => _error = e.message);
    }
  }

  void _setDate(DateTime date) {
    setState(() => _date = dateOnly(date));
    _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _today.subtract(const Duration(days: 365)),
      lastDate: _today.add(const Duration(days: 90)),
    );
    if (picked != null) _setDate(picked);
  }

  Future<void> _mark(QueueItem item, AppointmentStatus status) async {
    final completing = status == AppointmentStatus.completed;
    if (!completing) {
      final ok = await confirmDialog(
        context,
        title: 'Mark as no-show?',
        message:
            '${item.patientName} (${timeLabel(item.slotTime)}) will be '
            'marked as not attended.',
        confirmLabel: 'Mark no-show',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy.add(item.id));
    try {
      await _repo.setStatus(item.id, status);
      if (!mounted) return;
      showToast(
        context,
        completing
            ? 'Visit with ${item.patientName} completed'
            : '${item.patientName} marked as no-show',
      );
      await _load(quiet: true);
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(item.id));
    }
  }

  void _openRx(QueueItem item) {
    context.push(
      '/doctor/queue/${item.id}/prescription',
      extra:
          '${item.patientName}  ·  ${dayLabel(_date)}, '
          '${timeLabel(item.slotTime)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 900) / 2);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: side, vertical: 16),
          children: [_dateBar(), const SizedBox(height: 12), ..._body(context)],
        );
      },
    );
  }

  Widget _dateBar() {
    final isToday = _date == _today;
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous day',
          onPressed: () => _setDate(_date.subtract(const Duration(days: 1))),
          icon: const Icon(Icons.chevron_left),
        ),
        TextButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today, size: 18),
          label: Text(isToday ? 'Today, ${dayLabel(_date)}' : dayLabel(_date)),
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: () => _setDate(_date.add(const Duration(days: 1))),
          icon: const Icon(Icons.chevron_right),
        ),
        const Spacer(),
        if (!isToday)
          TextButton(
            onPressed: () => _setDate(_today),
            child: const Text('Today'),
          ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  List<Widget> _body(BuildContext context) {
    if (_error != null) return [ErrorView(message: _error!, onRetry: _load)];
    final items = _items;
    if (items == null) {
      return const [Padding(padding: EdgeInsets.all(48), child: LoadingView())];
    }
    final scheme = Theme.of(context).colorScheme;
    int count(AppointmentStatus s) => items.where((i) => i.status == s).length;
    return [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _Stat(label: 'Total', value: items.length, color: scheme.onSurface),
          _Stat(
            label: 'Waiting',
            value: count(AppointmentStatus.confirmed),
            color: scheme.primary,
          ),
          _Stat(
            label: 'Completed',
            value: count(AppointmentStatus.completed),
            color: Colors.green.shade700,
          ),
          _Stat(
            label: 'No-show',
            value: count(AppointmentStatus.noShow),
            color: Colors.orange.shade800,
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (items.isEmpty)
        const EmptyView(
          icon: Icons.event_available,
          message: 'No appointments on this day',
        )
      else
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _queueTile(context, item),
          ),
    ];
  }

  Widget _queueTile(BuildContext context, QueueItem item) {
    final theme = Theme.of(context);
    final busy = _busy.contains(item.id);
    final canAct =
        item.status == AppointmentStatus.confirmed && !_date.isAfter(_today);
    final actions = <Widget>[
      if (canAct) ...[
        FilledButton.icon(
          onPressed: busy
              ? null
              : () => _mark(item, AppointmentStatus.completed),
          icon: const Icon(Icons.check),
          label: const Text('Complete'),
        ),
        OutlinedButton(
          onPressed: busy ? null : () => _mark(item, AppointmentStatus.noShow),
          child: const Text('No-show'),
        ),
      ],
      if (item.status == AppointmentStatus.completed)
        OutlinedButton.icon(
          onPressed: () => _openRx(item),
          icon: const Icon(Icons.medication_outlined),
          label: const Text('Prescription'),
        ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: Text(
                timeLabel(item.slotTime),
                style: theme.textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.patientName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      StatusChip(
                        label: item.status.label,
                        color: appointmentStatusColor(
                          item.status,
                          theme.colorScheme,
                        ),
                      ),
                    ],
                  ),
                  if (item.details.isNotEmpty)
                    Text(item.details, style: theme.textTheme.bodySmall),
                  if (item.reason.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Reason: ${item.reason}'),
                    ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 140,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: text.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label, style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
