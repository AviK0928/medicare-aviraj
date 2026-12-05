import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/core/theme/app_theme.dart';
import 'package:provider/provider.dart';

class MediCareApp extends StatelessWidget {
  const MediCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: const _AuthCheck(),
    );
  }
}

class _AuthCheck extends StatelessWidget {
  const _AuthCheck();

  Future<void> _login(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    try {
      await auth.login('priya@medicare.in', 'patient123', Role.patient);
    } on ApiError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final Widget body;
    if (!auth.ready) {
      body = const CircularProgressIndicator();
    } else if (user == null) {
      body = FilledButton(
        onPressed: () => _login(context),
        child: const Text('Log in as Priya'),
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${user.name} · ${user.role.name}'),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: auth.logout, child: const Text('Log out')),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('MediCare')),
      body: Center(child: body),
    );
  }
}
