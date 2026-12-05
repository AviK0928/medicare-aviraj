import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/router/app_router.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:provider/provider.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthProvider()..restore();
  final dio = auth.api.dio;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        Provider.value(value: DoctorRepository(dio)),
        Provider.value(value: AppointmentRepository(dio)),
      ],
      child: MediCareApp(router: buildRouter(auth)),
    ),
  );
}
