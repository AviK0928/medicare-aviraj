import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/utils/validators.dart';
import 'package:medicare_app/core/widgets/async_view.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/features/dashboard/widgets/dashboard_parts.dart';
import 'package:medicare_app/features/users/models/user_details.dart';
import 'package:medicare_app/features/users/user_repository.dart';
import 'package:medicare_app/features/users/widgets/doctor_fields.dart';
import 'package:medicare_app/features/users/widgets/patient_fields.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AsyncView<UserDetails>(
      load: context.read<UserRepository>().me,
      builder: (context, user, _) => _ProfileBody(user: user),
    );
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({required this.user});

  final UserDetails user;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  late final _repo = context.read<UserRepository>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _patient = PatientFieldsController(widget.user.patient);
  late final _doctor = DoctorFieldsController(widget.user.doctor);
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _phone, _current, _next, _confirm]) {
      c.dispose();
    }
    _patient.dispose();
    _doctor.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    final auth = context.read<AuthProvider>();
    await _repo.updateMe({
      'name': _name.text.trim(),
      'phone': _phone.text.trim(),
    });
    await auth.refreshUser();
  }

  Future<void> _changePassword() async {
    await _repo.changePassword(_current.text, _next.text);
    for (final c in [_current, _next, _confirm]) {
      c.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    return DashboardList(
      children: [
        Text(u.name, style: Theme.of(context).textTheme.headlineSmall),
        Text('${u.role.label}  ·  ${u.email}'),
        const SizedBox(height: 16),
        _FormCard(
          title: 'Account',
          success: 'Account updated',
          onSave: _saveAccount,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
          ],
        ),
        if (u.role == Role.patient)
          _FormCard(
            title: 'Medical details',
            success: 'Medical details saved',
            onSave: () => _repo.updatePatientProfile(_patient.toJson()),
            children: [PatientFields(controller: _patient)],
          ),
        if (u.role == Role.doctor)
          _FormCard(
            title: 'Practice and timings',
            success: 'Practice details saved',
            check: _doctor.validate,
            onSave: () => _repo.updateDoctorProfile(_doctor.toJson()),
            children: [DoctorFields(controller: _doctor)],
          ),
        _FormCard(
          title: 'Change password',
          success: 'Password changed',
          saveLabel: 'Change password',
          onSave: _changePassword,
          children: [
            TextFormField(
              controller: _current,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
              validator: (v) => Validators.required(v, 'Current password'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _next,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm new password',
              ),
              validator: (v) =>
                  v == _next.text ? null : 'Passwords do not match',
            ),
          ],
        ),
      ],
    );
  }
}

class _FormCard extends StatefulWidget {
  const _FormCard({
    required this.title,
    required this.success,
    required this.onSave,
    required this.children,
    this.check,
    this.saveLabel = 'Save',
  });

  final String title;
  final String success;
  final Future<void> Function() onSave;
  final String? Function()? check;
  final List<Widget> children;
  final String saveLabel;

  @override
  State<_FormCard> createState() => _FormCardState();
}

class _FormCardState extends State<_FormCard> {
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final problem = widget.check?.call();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave();
      if (mounted) showToast(context, widget.success);
    } on ApiError catch (e) {
      if (mounted) {
        setState(
          () => _error = e.fieldErrors.isEmpty
              ? e.message
              : e.fieldErrors.values.first,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: widget.title,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.children,
              if (_error != null) ...[
                const SizedBox(height: 8),
                FormErrorBanner(_error!),
              ],
              const SizedBox(height: 12),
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
                      : Text(widget.saveLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
