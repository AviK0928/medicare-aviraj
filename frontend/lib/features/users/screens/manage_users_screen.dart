import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/confirm_dialog.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/core/widgets/status_chip.dart';
import 'package:medicare_app/features/users/models/user_details.dart';
import 'package:medicare_app/features/users/user_repository.dart';
import 'package:medicare_app/features/users/widgets/user_form_dialog.dart';
import 'package:provider/provider.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key, required this.role});

  final Role role;

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  late final _repo = context.read<UserRepository>();
  final _search = TextEditingController();
  String _status = 'all';
  late final _list = PagedController<UserDetails>(
    (page) => _repo.list(
      role: widget.role,
      q: _search.text.trim(),
      active: switch (_status) {
        'active' => true,
        'inactive' => false,
        _ => null,
      },
      page: page,
    ),
  );

  @override
  void initState() {
    super.initState();
    _list.reload();
  }

  @override
  void dispose() {
    _list.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _openForm([UserDetails? u]) async {
    final saved = await showUserForm(context, role: widget.role, user: u);
    if (!saved || !mounted) return;
    showToast(
      context,
      u == null ? '${widget.role.label} added' : '${u.name} updated',
    );
    _list.reload();
  }

  Future<void> _toggle(UserDetails u) async {
    final deactivate = u.active;
    final ok = await confirmDialog(
      context,
      title: '${deactivate ? 'Deactivate' : 'Activate'} ${u.name}?',
      message: deactivate
          ? 'They will not be able to log in'
                '${widget.role == Role.doctor ? ' and will be hidden from doctor search' : ''}. '
                'Their history is kept.'
          : 'They will be able to log in again.',
      confirmLabel: deactivate ? 'Deactivate' : 'Activate',
      destructive: deactivate,
    );
    if (!ok || !mounted) return;
    try {
      await _repo.setActive(u.id, !deactivate);
      if (!mounted) return;
      showToast(
        context,
        '${u.name} ${deactivate ? 'deactivated' : 'activated'}',
      );
      _list.reload();
    } on ApiError catch (e) {
      if (mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plural = '${widget.role.label.toLowerCase()}s';
    return PagedListView<UserDetails>(
      controller: _list,
      header: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Search $plural by name, email or phone',
                  prefixIcon: const Icon(Icons.search),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _list.reload(),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: Text('Add ${widget.role.label.toLowerCase()}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('All')),
              ButtonSegment(value: 'active', label: Text('Active')),
              ButtonSegment(value: 'inactive', label: Text('Inactive')),
            ],
            selected: {_status},
            onSelectionChanged: (s) {
              setState(() => _status = s.first);
              _list.reload();
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.person_search_outlined,
      emptyMessage: 'No $plural found',
      itemBuilder: (context, u) => _tile(u),
    );
  }

  Widget _tile(UserDetails u) {
    final theme = Theme.of(context);
    final d = u.doctor;
    final p = u.patient;
    final details = [
      if (d != null) ...[
        d.specialization,
        money(d.consultationFee),
        '${d.experienceYears} yrs',
        d.available ? 'Accepting appointments' : 'Not accepting',
      ],
      if (p != null && p.summary.isNotEmpty) p.summary,
    ].join('  ·  ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(child: Text(u.name.replaceFirst('Dr. ', '')[0])),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(u.name, style: theme.textTheme.titleMedium),
                      if (!u.active)
                        StatusChip(
                          label: 'Inactive',
                          color: theme.colorScheme.error,
                        ),
                    ],
                  ),
                  Text(
                    '${u.email}  ·  ${u.phone}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (details.isNotEmpty)
                    Text(details, style: theme.textTheme.bodySmall),
                  if (u.createdAt != null)
                    Text(
                      'Joined ${fullDate(u.createdAt!)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _openForm(u),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                      TextButton.icon(
                        onPressed: () => _toggle(u),
                        style: u.active
                            ? TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                              )
                            : null,
                        icon: Icon(
                          u.active ? Icons.block : Icons.check_circle_outline,
                        ),
                        label: Text(u.active ? 'Deactivate' : 'Activate'),
                      ),
                    ],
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
