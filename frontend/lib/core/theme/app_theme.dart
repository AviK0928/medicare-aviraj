import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const seed = Color(0xFF0F766E);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
  );
}
