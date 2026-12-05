import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/validators.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/features/users/models/user_details.dart';
import 'package:medicare_app/features/users/user_repository.dart';
import 'package:medicare_app/features/users/widgets/doctor_fields.dart';
import 'package:medicare_app/features/users/widgets/patient_fields.dart';
import 'package:provider/provider.dart';

Future<bool> showUserForm(
  BuildContext context, {
  required Role role,
  UserDetails? user,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _UserForm(role: role, user: user),
  );
  return saved ?? false;
}

class _UserForm extends StatefulWidget {
  const _UserForm({required this.role, this.user});

  final Role role;
  final UserDetails? user;

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  late final _repo = context.read<UserRepository>();
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  late final _email = TextEditingController(text: widget.user?.email);
  final _password = TextEditingController();
  late final _phone = TextEditingController(text: widget.user?.phone);
  late final _patient = PatientFieldsController(widget.user?.patient);
  late final _doctor = DoctorFieldsController(widget.user?.doctor);
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.user == null;
  bool get _isDoctor => widget.role == Role.doctor;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _phone]) {
      c.dispose();
    }
    _patient.dispose();
    _doctor.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final extra = _isDoctor ? _doctor.validate() : null;
    if (extra != null) {
      setState(() => _error = extra);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = {
      'name': _name.text.trim(),
      'phone': _phone.text.trim(),
      if (_isNew) ...{
        'email': _email.text.trim(),
        'password': _password.text,
        'role': widget.role.name.toUpperCase(),
      },
      if (_isDoctor)
        'doctor': _doctor.toJson()
      else
        'patient': _patient.toJson(),
    };
    try {
      if (_isNew) {
        await _repo.create(body);
      } else {
        await _repo.update(widget.user!.id, body);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.fieldErrors.isEmpty
            ? e.message
            : '${e.fieldErrors.keys.first}: ${e.fieldErrors.values.first}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final what = widget.role.label.toLowerCase();
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isNew ? 'Add $what' : 'Edit ${widget.user!.name}',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: 'Full name',
                    hintText: _isDoctor ? 'e.g. Dr. Asha Nair' : null,
                  ),
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  enabled: _isNew,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: _isNew ? Validators.email : null,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: Validators.phone,
                      ),
                    ),
                    if (_isNew) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _password,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Initial password',
                          ),
                          validator: Validators.password,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _isDoctor ? 'Practice' : 'Medical details',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (_isDoctor)
                  DoctorFields(controller: _doctor)
                else
                  PatientFields(controller: _patient),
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
                              child: CircularProgressIndicator(strokeWidth: 2),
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
    );
  }
}
