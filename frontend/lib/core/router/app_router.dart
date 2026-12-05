import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:medicare_app/core/widgets/app_shell.dart';
import 'package:medicare_app/core/widgets/not_found_screen.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/auth/screens/login_screen.dart';
import 'package:medicare_app/features/auth/screens/register_screen.dart';
import 'package:medicare_app/features/doctors/screens/doctor_profile_screen.dart';
import 'package:medicare_app/features/doctors/screens/doctor_search_screen.dart';
import 'package:provider/provider.dart';

const _sections = {'/patient', '/doctor', '/pharmacy', '/admin'};

final _screens = <String, Widget Function()>{
  '/patient/doctors': () => const DoctorSearchScreen(),
};

final _children = <String, List<RouteBase>>{
  '/patient/doctors': [
    GoRoute(
      path: ':id',
      pageBuilder: (context, state) {
        final id = int.tryParse(state.pathParameters['id']!) ?? 0;
        return NoTransitionPage(
          child: DoctorProfileScreen(key: ValueKey(id), doctorId: id),
        );
      },
    ),
  ],
};

String homeFor(Role role) => navItemsFor(role).first.path;

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    refreshListenable: auth,
    redirect: (context, state) => _redirect(auth, state.uri),
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _Splash()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          for (final role in Role.values)
            for (final item in navItemsFor(role))
              GoRoute(
                path: item.path,
                pageBuilder: (context, state) => NoTransitionPage(
                  child:
                      _screens[item.path]?.call() ??
                      EmptyView(
                        icon: Icons.construction_outlined,
                        message: '${item.label} is coming soon',
                      ),
                ),
                routes: _children[item.path] ?? const [],
              ),
        ],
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
  if (_sections.contains(section) && section != home) return home;
  return null;
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final error = auth.restoreError;
    if (error != null) {
      return Scaffold(
        body: ErrorView(message: error, onRetry: auth.restore),
      );
    }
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
