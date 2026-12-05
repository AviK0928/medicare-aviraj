import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';

class PrescriptionRepository {
  PrescriptionRepository(this._dio);

  final Dio _dio;

  Future<Prescription?> forAppointment(int appointmentId) async {
    try {
      return await apiCall(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/appointments/$appointmentId/prescription',
        );
        return Prescription.fromJson(res.data!);
      });
    } on ApiError catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  Future<Prescription> create(
    int appointmentId,
    String notes,
    List<Map<String, dynamic>> items,
  ) {
    return apiCall(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/appointments/$appointmentId/prescription',
        data: {'notes': notes, 'items': items},
      );
      return Prescription.fromJson(res.data!);
    });
  }

  Future<Prescription> update(
    int id,
    String notes,
    List<Map<String, dynamic>> items,
  ) {
    return apiCall(() async {
      final res = await _dio.put<Map<String, dynamic>>(
        '/prescriptions/$id',
        data: {'notes': notes, 'items': items},
      );
      return Prescription.fromJson(res.data!);
    });
  }

  Future<Paged<PrescriptionSummary>> list({String q = '', int page = 0}) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/prescriptions',
        queryParameters: {if (q.isNotEmpty) 'q': q, 'page': page},
      );
      return Paged.fromJson(res.data!, PrescriptionSummary.fromJson);
    });
  }

  Future<Prescription> byId(int id) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>('/prescriptions/$id');
      return Prescription.fromJson(res.data!);
    });
  }
}
