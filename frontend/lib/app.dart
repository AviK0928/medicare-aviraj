import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/theme/app_theme.dart';

class MediCareApp extends StatelessWidget {
  const MediCareApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MediCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        // Needed until all dependencies migrate to material_ui.
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      routerConfig: router,
    );
  }
}
