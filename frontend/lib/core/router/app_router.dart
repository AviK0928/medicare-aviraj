import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/widgets/not_found_screen.dart';
import 'package:provider/provider.dart';

const _homes = {
  Role.patient: '/patient',
  Role.doctor: '/doctor',
  Role.pharmacist: '/pharmacy',
  Role.admin: '/admin',
};

String homeFor(Role role) => _homes[role]!;

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    refreshListenable: auth,
    redirect: (context, state) => _redirect(auth, state.uri),
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _Splash()),
      GoRoute(path: '/login', builder: (context, state) => const _TempLogin()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const _TempLogin(),
      ),
      for (final entry in _homes.entries)
        GoRoute(
          path: entry.value,
          builder: (context, state) => _TempHome(entry.key),
        ),
    ],
  );
}

String? _redirect(AuthProvider auth, Uri uri) {
  final path = uri.path;
  if (!auth.ready) {
    if (path == '/') return null;
    return Uri(path: '/', queryParameters: {'from': '$uri'}).toString();
  }
  final user = auth.user;
  final isPublic = path == '/login' || path == '/register';
  if (user == null) return isPublic ? null : '/login';
  final home = homeFor(user.role);
  if (path == '/') return uri.queryParameters['from'] ?? home;
  if (isPublic) return home;
  final section = '/${uri.pathSegments.first}';
  if (_homes.containsValue(section) && section != home) return home;
  return null;
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('MediCare', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _TempLogin extends StatelessWidget {
  const _TempLogin();

  static const _demo = {
    Role.patient: ('priya@medicare.in', 'patient123'),
    Role.doctor: ('dr.rao@medicare.in', 'doctor123'),
    Role.pharmacist: ('pharma@medicare.in', 'pharma123'),
    Role.admin: ('admin@medicare.in', 'admin123'),
  };

  Future<void> _login(BuildContext context, Role role) async {
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    final (email, password) = _demo[role]!;
    try {
      await auth.login(email, password, role);
    } on ApiError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login (temporary)')),
      body: Center(
        child: Wrap(
          spacing: 12,
          children: [
            for (final role in Role.values)
              FilledButton(
                onPressed: () => _login(context, role),
                child: Text(role.name),
              ),
          ],
        ),
      ),
    );
  }
}

class _TempHome extends StatelessWidget {
  const _TempHome(this.role);

  final Role role;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text('${role.name} home'),
        actions: [
          IconButton(onPressed: auth.logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Center(child: Text(auth.user?.name ?? '')),
    );
  }
}
