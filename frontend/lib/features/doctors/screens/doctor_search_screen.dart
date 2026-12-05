import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';
import 'package:medicare_app/features/doctors/widgets/doctor_card_tile.dart';
import 'package:medicare_app/features/doctors/widgets/doctor_filters_sheet.dart';
import 'package:provider/provider.dart';

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key, this.basePath = '/patient/doctors'});

  final String basePath;

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  late final _repo = context.read<DoctorRepository>();
  final _query = DoctorQuery();
  final _search = TextEditingController();
  final List<DoctorCard> _doctors = [];
  List<String> _specs = const [];
  int _page = 0;
  int _total = 0;
  int _seq = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSpecs();
    _reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadSpecs() async {
    try {
      final specs = await _repo.specializations();
      if (mounted) setState(() => _specs = specs);
    } on ApiError {
      // The chips are optional; search still works without them.
    }
  }

  Future<void> _reload() async {
    final seq = ++_seq;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _repo.search(_query, 0);
      if (!mounted || seq != _seq) return;
      setState(() {
        _doctors
          ..clear()
          ..addAll(page.content);
        _page = 0;
        _total = page.totalElements;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } on ApiError catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final page = await _repo.search(_query, _page + 1);
      if (!mounted) return;
      setState(() {
        _doctors.addAll(page.content);
        _page = page.page;
        _hasMore = page.hasMore;
      });
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _apply(void Function() change) {
    change();
    _reload();
  }

  int get _filterCount => [
    _query.minFee ?? _query.maxFee,
    _query.minRating,
    _query.minExp,
    _query.available,
  ].where((v) => v != null).length;

  Future<void> _openFilters() async {
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => DoctorFiltersSheet(query: _query),
    );
    if (applied ?? false) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _searchBar(context),
        const SizedBox(height: 12),
        _specChips(),
        const SizedBox(height: 8),
        _resultsHeader(context),
        const SizedBox(height: 8),
        _results(),
      ],
    );
  }

  Widget _searchBar(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final filtersIcon = Badge(
      isLabelVisible: _filterCount > 0,
      label: Text('$_filterCount'),
      child: const Icon(Icons.tune),
    );
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: 'Search by name, specialization or symptom',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        _apply(() => _query.q = '');
                      },
                    ),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            onSubmitted: (v) => _apply(() => _query.q = v.trim()),
          ),
        ),
        const SizedBox(width: 8),
        if (wide) ...[
          FilledButton(
            onPressed: () => _apply(() => _query.q = _search.text.trim()),
            child: const Text('Search'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _openFilters,
            icon: filtersIcon,
            label: const Text('Filters'),
          ),
        ] else
          IconButton.outlined(onPressed: _openFilters, icon: filtersIcon),
      ],
    );
  }

  Widget _specChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final spec in ['', ..._specs])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(spec.isEmpty ? 'All' : spec),
                selected: _query.spec == spec,
                onSelected: (_) => _apply(() => _query.spec = spec),
              ),
            ),
        ],
      ),
    );
  }

  Widget _resultsHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _loading
                ? 'Searching…'
                : (_error != null ? '' : '$_total doctors found'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        DropdownButton<String>(
          value: _query.sort,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: 'rating', child: Text('Top rated')),
            DropdownMenuItem(value: 'fee', child: Text('Fee: low to high')),
            DropdownMenuItem(
              value: 'experience',
              child: Text('Most experienced'),
            ),
          ],
          onChanged: (v) => _apply(() => _query.sort = v!),
        ),
      ],
    );
  }

  Widget _results() {
    if (_loading) {
      return const Padding(padding: EdgeInsets.all(48), child: LoadingView());
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _reload);
    }
    if (_doctors.isEmpty) {
      return const EmptyView(
        icon: Icons.search_off,
        message: 'No doctors found. Try another search or clear the filters.',
      );
    }
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 16.0;
            final cols = (constraints.maxWidth / 340).floor().clamp(1, 4);
            final width = ((constraints.maxWidth - gap * (cols - 1)) / cols)
                .floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final d in _doctors)
                  SizedBox(
                    width: width,
                    child: DoctorCardTile(
                      doctor: d,
                      onBook: () =>
                          context.go('${widget.basePath}/${d.id}/book'),
                      onView: () => context.go('${widget.basePath}/${d.id}'),
                    ),
                  ),
              ],
            );
          },
        ),
        if (_hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _loadingMore
                ? const CircularProgressIndicator()
                : OutlinedButton(
                    onPressed: _loadMore,
                    child: const Text('Load more'),
                  ),
          ),
      ],
    );
  }
}
