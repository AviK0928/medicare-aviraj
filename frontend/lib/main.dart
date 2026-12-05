import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/app.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/router/app_router.dart';
import 'package:medicare_app/features/appointments/appointment_repository.dart';
import 'package:medicare_app/features/doctors/doctor_repository.dart';
import 'package:medicare_app/features/pharmacy/medicine_repository.dart';
import 'package:medicare_app/features/prescriptions/prescription_repository.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final auth = AuthProvider()..restore();
  final dio = auth.api.dio;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        Provider.value(value: DoctorRepository(dio)),
        Provider.value(value: AppointmentRepository(dio)),
        Provider.value(value: MedicineRepository(dio)),
        Provider.value(value: PrescriptionRepository(dio)),
      ],
      child: MediCareApp(router: buildRouter(auth)),
    ),
  );
}
