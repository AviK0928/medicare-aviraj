import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:medicare_app/core/widgets/app_shell.dart';
import 'package:medicare_app/core/widgets/not_found_screen.dart';
import 'package:medicare_app/core/widgets/state_views.dart';
import 'package:medicare_app/features/appointments/screens/appointments_screen.dart';
import 'package:medicare_app/features/appointments/screens/book_appointment_screen.dart';
import 'package:medicare_app/features/appointments/screens/doctor_queue_screen.dart';
import 'package:medicare_app/features/auth/screens/login_screen.dart';
import 'package:medicare_app/features/auth/screens/register_screen.dart';
import 'package:medicare_app/features/doctors/screens/doctor_profile_screen.dart';
import 'package:medicare_app/features/doctors/screens/doctor_search_screen.dart';
import 'package:medicare_app/features/pharmacy/screens/cart_screen.dart';
import 'package:medicare_app/features/pharmacy/screens/manage_medicines_screen.dart';
import 'package:medicare_app/features/pharmacy/screens/manage_orders_screen.dart';
import 'package:medicare_app/features/pharmacy/screens/pharmacy_screen.dart';
import 'package:medicare_app/features/prescriptions/screens/prescription_detail_screen.dart';
import 'package:medicare_app/features/prescriptions/screens/prescription_editor_screen.dart';
import 'package:medicare_app/features/prescriptions/screens/prescriptions_screen.dart';
import 'package:provider/provider.dart';
import 'package:medicare_app/features/lab/screens/lab_screen.dart';
import 'package:medicare_app/features/dashboard/screens/admin_dashboard_screen.dart';
import 'package:medicare_app/features/dashboard/screens/doctor_dashboard_screen.dart';
import 'package:medicare_app/features/dashboard/screens/patient_dashboard_screen.dart';
import 'package:medicare_app/features/dashboard/screens/pharmacist_dashboard_screen.dart';
import 'package:medicare_app/features/users/screens/manage_users_screen.dart';
import 'package:medicare_app/features/users/screens/profile_screen.dart';

const _sections = {'/patient', '/doctor', '/pharmacy', '/admin'};

final _screens = <String, Widget Function(GoRouterState state)>{
  '/patient': (_) => const PatientDashboardScreen(),
  '/doctor': (_) => const DoctorDashboardScreen(),
  '/pharmacy': (_) => const PharmacistDashboardScreen(),
  '/admin': (_) => const AdminDashboardScreen(),
  '/patient/doctors': (_) => const DoctorSearchScreen(),
  '/patient/appointments': (_) => const AppointmentsScreen(),
  '/patient/prescriptions': (_) => const PrescriptionsScreen(),
  '/patient/pharmacy': (state) {
    final tab = state.uri.queryParameters['tab'] ?? 'medicines';
    return PharmacyScreen(key: ValueKey(tab), initialTab: tab);
  },
  '/patient/lab': (_) => const LabScreen(),
  '/patient/profile': (_) => const ProfileScreen(),
  '/doctor/queue': (_) => const DoctorQueueScreen(),
  '/doctor/appointments': (_) => const AppointmentsScreen(),
  '/doctor/prescriptions': (_) => const PrescriptionsScreen(),
  '/doctor/lab': (_) => const LabScreen(),
  '/doctor/profile': (_) => const ProfileScreen(),
  '/pharmacy/medicines': (_) => const ManageMedicinesScreen(),
  '/pharmacy/orders': (_) => const ManageOrdersScreen(),
  '/pharmacy/profile': (_) => const ProfileScreen(),
  '/admin/appointments': (_) => const AppointmentsScreen(),
  '/admin/prescriptions': (_) => const PrescriptionsScreen(),
  '/admin/medicines': (_) => const ManageMedicinesScreen(),
  '/admin/orders': (_) => const ManageOrdersScreen(),
  '/admin/lab': (_) => const LabScreen(),
  '/admin/doctors': (_) =>
      const ManageUsersScreen(key: ValueKey('doctors'), role: Role.doctor),
  '/admin/patients': (_) =>
      const ManageUsersScreen(key: ValueKey('patients'), role: Role.patient),
  '/admin/profile': (_) => const ProfileScreen(),
};

int _id(GoRouterState state) => int.tryParse(state.pathParameters['id']!) ?? 0;

GoRoute _rxEditorRoute() => GoRoute(
  path: ':id/prescription',
  pageBuilder: (context, state) => NoTransitionPage(
    child: PrescriptionEditorScreen(
      key: ValueKey(_id(state)),
      appointmentId: _id(state),
      subtitle: state.extra as String?,
    ),
  ),
);

GoRoute _rxDetailRoute() => GoRoute(
  path: ':id',
  pageBuilder: (context, state) => NoTransitionPage(
    child: PrescriptionDetailScreen(
      key: ValueKey(_id(state)),
      prescriptionId: _id(state),
    ),
  ),
);

final _children = <String, List<RouteBase>>{
  '/patient/doctors': [
    GoRoute(
      path: ':id',
      pageBuilder: (context, state) => NoTransitionPage(
        child: DoctorProfileScreen(
          key: ValueKey(_id(state)),
          doctorId: _id(state),
        ),
      ),
      routes: [
        GoRoute(
          path: 'book',
          pageBuilder: (context, state) => NoTransitionPage(
            child: BookAppointmentScreen(
              key: ValueKey(_id(state)),
              doctorId: _id(state),
            ),
          ),
        ),
      ],
    ),
  ],
  '/patient/prescriptions': [_rxDetailRoute()],
  '/patient/pharmacy': [
    GoRoute(
      path: 'cart',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: CartScreen()),
    ),
  ],
  '/doctor/queue': [_rxEditorRoute()],
  '/doctor/appointments': [_rxEditorRoute()],
  '/doctor/prescriptions': [_rxDetailRoute()],
  '/admin/appointments': [_rxEditorRoute()],
  '/admin/prescriptions': [_rxDetailRoute()],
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
                      _screens[item.path]?.call(state) ??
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
