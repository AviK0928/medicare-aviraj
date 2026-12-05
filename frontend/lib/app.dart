import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/theme/app_theme.dart';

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
      home: Scaffold(
        appBar: AppBar(title: const Text('MediCare')),
        body: Center(
          child: FilledButton(
            onPressed: () {},
            child: const Text('Theme check'),
          ),
        ),
      ),
    );
  }
}
