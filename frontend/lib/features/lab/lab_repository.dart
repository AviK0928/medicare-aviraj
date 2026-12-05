import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/lab/models/lab.dart';

class LabRepository {
  LabRepository(this._dio);

  final Dio _dio;

  Future<Paged<LabTest>> tests({String q = '', int page = 0}) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/lab-tests',
        queryParameters: {if (q.isNotEmpty) 'q': q, 'page': page},
      );
      return Paged.fromJson(res.data!, LabTest.fromJson);
    });
  }

  Future<void> book(int labTestId, DateTime date, {int? patientId}) async {
    await apiCall(
      () => _dio.post<void>(
        '/lab-bookings',
        data: {
          'labTestId': labTestId,
          'date': apiDate(date),
          'patientId': ?patientId,
        },
      ),
    );
  }

  Future<Paged<LabBooking>> bookings({LabStatus? status, int page = 0}) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/lab-bookings',
        queryParameters: {'status': ?status?.api, 'page': page},
      );
      return Paged.fromJson(res.data!, LabBooking.fromJson);
    });
  }

  Future<void> advance(int id, LabStatus status) async {
    await apiCall(
      () => _dio.patch<void>(
        '/lab-bookings/$id/status',
        data: {'status': status.api},
      ),
    );
  }

  Future<LabReport> report(int id) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/lab-bookings/$id/report',
      );
      return LabReport.fromJson(res.data!);
    });
  }
}
