import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/core/widgets/paged_list_view.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:provider/provider.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  late final _repo = context.read<PrescriptionRepository>();
  late final _role = context.read<AuthProvider>().user!.role;
  late final _base = navItemsFor(_role).first.path;
  final _search = TextEditingController();
  late final _list = PagedController<PrescriptionSummary>(
    (page) => _repo.list(q: _search.text.trim(), page: page),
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

  @override
  Widget build(BuildContext context) {
    return PagedListView<PrescriptionSummary>(
      controller: _list,
      header: [
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: switch (_role) {
              Role.patient => 'Search by doctor',
              Role.doctor => 'Search by patient',
              _ => 'Search by patient or doctor',
            },
            prefixIcon: const Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _list.reload(),
        ),
        const SizedBox(height: 16),
      ],
      emptyIcon: Icons.receipt_long_outlined,
      emptyMessage: 'No prescriptions found',
      itemBuilder: (context, rx) => _tile(rx),
    );
  }

  Widget _tile(PrescriptionSummary rx) {
    final title = switch (_role) {
      Role.patient => rx.doctorName,
      _ => rx.patientName,
    };
    final who = switch (_role) {
      Role.patient => rx.specialization,
      Role.doctor => 'Visit with you',
      _ => 'by ${rx.doctorName} (${rx.specialization})',
    };
    final count = rx.itemCount == 1
        ? '1 medicine'
        : '${rx.itemCount} medicines';
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(child: Icon(Icons.receipt_long_outlined)),
        title: Text(title),
        subtitle: Text('$who\n${fullDate(rx.visitDate)}  ·  $count'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('$_base/prescriptions/${rx.id}'),
      ),
    );
  }
}
