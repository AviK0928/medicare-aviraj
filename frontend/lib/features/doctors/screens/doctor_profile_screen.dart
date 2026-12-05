import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';
import 'package:medicare_app/features/doctors/widgets/review_tile.dart';
import 'package:provider/provider.dart';

const _dayNames = {
  'MON': 'Mon',
  'TUE': 'Tue',
  'WED': 'Wed',
  'THU': 'Thu',
  'FRI': 'Fri',
  'SAT': 'Sat',
  'SUN': 'Sun',
};

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({
    super.key,
    required this.doctorId,
    this.basePath = '/patient/doctors',
  });

  final int doctorId;
  final String basePath;

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  late final _repo = context.read<DoctorRepository>();
  DoctorProfile? _profile;
  final List<Review> _reviews = [];
  int _reviewPage = 0;
  bool _hasMore = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _profile = null;
    });
    try {
      final profile = await _repo.byId(widget.doctorId);
      final reviews = await _repo.reviews(widget.doctorId, 0);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _reviews
          ..clear()
          ..addAll(reviews.content);
        _reviewPage = 0;
        _hasMore = reviews.hasMore;
      });
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final page = await _repo.reviews(widget.doctorId, _reviewPage + 1);
      if (!mounted) return;
      setState(() {
        _reviews.addAll(page.content);
        _reviewPage = page.page;
        _hasMore = page.hasMore;
      });
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final Widget body;
    if (_error != null) {
      body = ErrorView(message: _error!, onRetry: _load);
    } else if (profile == null) {
      body = const LoadingView();
    } else {
      body = _content(context, profile);
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextButton.icon(
              onPressed: () => context.go(widget.basePath),
              icon: const Icon(Icons.arrow_back),
              label: const Text('All doctors'),
            ),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  Widget _content(BuildContext context, DoctorProfile p) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = p.card;
    final next = c.nextSlot;
    final t = p.timings;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: scheme.primaryContainer,
                              child: Text(
                                c.initial,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.name,
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  Text(
                                    c.specialization,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: scheme.primary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${c.experienceYears} yrs exp  ·  '
                                    '★ ${c.rating.toStringAsFixed(1)}  '
                                    '(${p.reviewCount} reviews)',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            Text(
                              'Consultation fee: ${money(c.consultationFee)}',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              next == null
                                  ? 'No upcoming slots'
                                  : 'Next slot: ${slotLabel(next)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () =>
                              context.go('${widget.basePath}/${c.id}/book'),
                          icon: const Icon(Icons.event_available),
                          label: const Text('Book appointment'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (p.bio.isNotEmpty || p.qualifications.isNotEmpty)
                  _Section(
                    title: 'About',
                    children: [
                      if (p.bio.isNotEmpty) Text(p.bio),
                      if (p.qualifications.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Qualifications',
                          style: theme.textTheme.labelLarge,
                        ),
                        Text(p.qualifications),
                      ],
                    ],
                  ),
                _Section(
                  title: 'Timings',
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final MapEntry(key: code, value: name)
                            in _dayNames.entries)
                          Chip(
                            label: Text(
                              name,
                              style: t.days.contains(code)
                                  ? null
                                  : TextStyle(
                                      color: scheme.outline,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                            ),
                            backgroundColor: t.days.contains(code)
                                ? scheme.primaryContainer
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${timeLabel(t.start)} – ${timeLabel(t.end)}  ·  '
                      '${t.slotMinutes}-minute slots',
                    ),
                  ],
                ),
                _Section(
                  title: 'Reviews (${p.reviewCount})',
                  children: [
                    if (_reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No reviews yet'),
                      )
                    else
                      for (final r in _reviews) ReviewTile(review: r),
                    if (_hasMore)
                      Center(
                        child: _loadingMore
                            ? const CircularProgressIndicator()
                            : TextButton(
                                onPressed: _loadMore,
                                child: const Text('Load more reviews'),
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
