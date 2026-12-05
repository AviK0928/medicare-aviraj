import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/utils/validators.dart';
import 'package:medicare_app/core/widgets/form_error_banner.dart';
import 'package:medicare_app/features/auth/widgets/auth_layout.dart';
import 'package:provider/provider.dart';

const _demoAccounts = {
  Role.patient: ('priya@medicare.in', 'patient123'),
  Role.doctor: ('dr.rao@medicare.in', 'doctor123'),
  Role.pharmacist: ('pharma@medicare.in', 'pharma123'),
  Role.admin: ('admin@medicare.in', 'admin123'),
};

const _roleIcons = {
  Role.patient: Icons.person_outline,
  Role.doctor: Icons.medical_services_outlined,
  Role.pharmacist: Icons.local_pharmacy_outlined,
  Role.admin: Icons.admin_panel_settings_outlined,
};

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Role _role = Role.patient;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _fillDemo(Role role) {
    final (email, password) = _demoAccounts[role]!;
    setState(() {
      _role = role;
      _email.text = email;
      _password.text = password;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    try {
      await auth.login(_email.text.trim(), _password.text, _role);
    } on ApiError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AuthLayout(
      side: Column(
        children: [
          for (final role in Role.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RoleCard(
                role: role,
                selected: role == _role,
                onTap: () => setState(() => _role = role),
              ),
            ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Welcome back', style: text.headlineMedium),
            const SizedBox(height: 4),
            const Text('Sign in to continue to MediCare'),
            const SizedBox(height: 24),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email address'),
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) => Validators.required(v, 'Password'),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Role>(
              key: ValueKey(_role),
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Role'),
              items: [
                for (final role in Role.values)
                  DropdownMenuItem(value: role, child: Text(role.label)),
              ],
              onChanged: (role) => setState(() => _role = role!),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please contact the admin to reset it'),
                  ),
                ),
                child: const Text('Forgot password?'),
              ),
            ),
            if (_error != null) ...[
              FormErrorBanner(_error!),
              const SizedBox(height: 16),
            ],
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Sign in'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/register'),
              child: const Text("Don't have an account? Register"),
            ),
            const SizedBox(height: 16),
            _DemoAccounts(onPick: _fillDemo),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final Role role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.surface : scheme.primaryContainer,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(_roleIcons[role]),
        title: Text(role.label),
        trailing: Icon(selected ? Icons.check_circle : Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _DemoAccounts extends StatelessWidget {
  const _DemoAccounts({required this.onPick});

  final void Function(Role role) onPick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: scheme.primaryContainer),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Demo accounts (tap to fill)',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            for (final MapEntry(key: role, value: (email, password))
                in _demoAccounts.entries)
              ListTile(
                dense: true,
                title: Text('${role.label}: $email / $password'),
                onTap: () => onPick(role),
              ),
          ],
        ),
      ),
    );
  }
}
