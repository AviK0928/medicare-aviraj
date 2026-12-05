import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/lab/lab_report_pdf.dart';
import 'package:medicare_app/features/lab/lab_repository.dart';
import 'package:medicare_app/features/lab/models/lab.dart';
import 'package:medicare_app/features/lab/widgets/book_lab_test_dialog.dart';
import 'package:medicare_app/features/lab/widgets/lab_booking_tile.dart';
import 'package:provider/provider.dart';

const _filters = {
  'all': null,
  'booked': LabStatus.booked,
  'sample': LabStatus.sampleCollected,
  'ready': LabStatus.reportReady,
};

class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  late final _repo = context.read<LabRepository>();
  late final _role = context.read<AuthProvider>().user!.role;
  late String _tab = _role == Role.patient ? 'tests' : 'bookings';
  String _filter = 'all';
  final _search = TextEditingController();
  final Set<int> _busy = {};
  late final _tests = PagedController<LabTest>(
    (page) => _repo.tests(q: _search.text.trim(), page: page),
  );
  late final _bookings = PagedController<LabBooking>(
    (page) => _repo.bookings(status: _filters[_filter], page: page),
  );

  @override
  void initState() {
    super.initState();
    if (_role == Role.patient) _tests.reload();
    _bookings.reload();
  }

  @override
  void dispose() {
    _tests.dispose();
    _bookings.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _book(LabTest t) async {
    final ok = await showBookLabTest(context, test: t);
    if (!ok || !mounted) return;
    showToast(context, '${t.name} booked');
    setState(() => _tab = 'bookings');
    _bookings.reload();
  }

  Future<void> _run(LabBooking b, Future<void> Function() action) async {
    setState(() => _busy.add(b.id));
    try {
      await action();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } catch (_) {
      if (mounted) showToast(context, 'Could not create the PDF', error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(b.id));
    }
  }

  void _download(LabBooking b) => _run(b, () async {
    final report = await _repo.report(b.id);
    await downloadLabReportPdf(report);
  });

  void _advance(LabBooking b) => _run(b, () async {
    final next = b.status.next!;
    await _repo.advance(b.id, next);
    if (!mounted) return;
    showToast(context, '${b.testName} for ${b.patientName}: ${next.label}');
    _bookings.reload();
  });

  @override
  Widget build(BuildContext context) {
    final patient = _role == Role.patient;
    final tabs = SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'tests', label: Text('Tests')),
        ButtonSegment(value: 'bookings', label: Text('My bookings')),
      ],
      selected: {_tab},
      showSelectedIcon: false,
      onSelectionChanged: (s) => setState(() => _tab = s.first),
    );

    if (patient && _tab == 'tests') {
      return PagedListView<LabTest>(
        controller: _tests,
        header: [
          Align(alignment: Alignment.centerLeft, child: tabs),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: 'Search tests',
              prefixIcon: Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _tests.reload(),
          ),
          const SizedBox(height: 16),
        ],
        emptyIcon: Icons.science_outlined,
        emptyMessage: 'No lab tests found',
        itemBuilder: (context, t) => _testTile(t),
      );
    }

    return PagedListView<LabBooking>(
      controller: _bookings,
      header: [
        if (patient) ...[
          Align(alignment: Alignment.centerLeft, child: tabs),
          const SizedBox(height: 16),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('All')),
              ButtonSegment(value: 'booked', label: Text('Booked')),
              ButtonSegment(value: 'sample', label: Text('Sample collected')),
              ButtonSegment(value: 'ready', label: Text('Report ready')),
            ],
            selected: {_filter},
            showSelectedIcon: false,
            onSelectionChanged: (s) {
              setState(() => _filter = s.first);
              _bookings.reload();
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.science_outlined,
      emptyMessage: _role == Role.doctor
          ? 'No lab tests ordered by you'
          : 'No lab bookings found',
      itemBuilder: (context, b) {
        final busy = _busy.contains(b.id);
        final next = b.status.next;
        return LabBookingTile(
          booking: b,
          showPatient: !patient,
          actions: [
            if (b.status == LabStatus.reportReady)
              OutlinedButton.icon(
                onPressed: busy ? null : () => _download(b),
                icon: const Icon(Icons.download),
                label: const Text('Download report'),
              ),
            if (_role == Role.admin && next != null)
              FilledButton.icon(
                onPressed: busy ? null : () => _advance(b),
                icon: const Icon(Icons.arrow_forward),
                label: Text('Mark ${next.label.toLowerCase()}'),
              ),
          ],
        );
      },
    );
  }

  Widget _testTile(LabTest t) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.name, style: text.titleMedium),
                  if (t.description.isNotEmpty)
                    Text(t.description, style: text.bodySmall),
                  Text(
                    '${money(t.price)}  ·  report in ${t.turnaroundHours} h',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.tonal(
              onPressed: () => _book(t),
              child: const Text('Book'),
            ),
          ],
        ),
      ),
    );
  }
}
