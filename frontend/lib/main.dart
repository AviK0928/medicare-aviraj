import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/router/app_router.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthProvider()..restore();
  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: MediCareApp(router: buildRouter(auth)),
    ),
  );
}
