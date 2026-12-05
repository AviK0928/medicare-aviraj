import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';

class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> _get(String path) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(path);
      return res.data!;
    });
  }

  Future<PatientDashboard> patient() async =>
      PatientDashboard.fromJson(await _get('/dashboard/patient'));

  Future<DoctorDashboard> doctor() async =>
      DoctorDashboard.fromJson(await _get('/dashboard/doctor'));

  Future<PharmacistDashboard> pharmacist() async =>
      PharmacistDashboard.fromJson(await _get('/dashboard/pharmacist'));

  Future<AdminDashboard> admin() async =>
      AdminDashboard.fromJson(await _get('/dashboard/admin'));

  Future<List<int>> exportAppointmentsCsv(DateTime from, DateTime to) {
    return apiCall(() async {
      final res = await _dio.get<List<int>>(
        '/admin/export/appointments.csv',
        queryParameters: {'from': apiDate(from), 'to': apiDate(to)},
        options: Options(responseType: ResponseType.bytes),
      );
      return res.data!;
    });
  }
}
