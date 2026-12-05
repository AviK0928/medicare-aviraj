import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthProvider()..restore();
  runApp(ChangeNotifierProvider.value(value: auth, child: const MediCareApp()));
}
