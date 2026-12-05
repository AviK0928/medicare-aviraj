import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/appointments/models/appointment.dart';

class AppointmentRepository {
  AppointmentRepository(this._dio);

  final Dio _dio;

  Future<Appointment> book({
    required int doctorId,
    required DateTime date,
    required String slotTime,
    String reason = '',
  }) {
    return apiCall(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/appointments',
        data: {
          'doctorId': doctorId,
          'date': apiDate(date),
          'slotTime': slotTime,
          if (reason.isNotEmpty) 'reason': reason,
        },
      );
      return Appointment.fromJson(res.data!);
    });
  }

  Future<Paged<Appointment>> list({
    String scope = 'upcoming',
    AppointmentStatus? status,
    String q = '',
    int page = 0,
  }) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/appointments',
        queryParameters: {
          'scope': scope,
          'status': ?status?.api,
          if (q.isNotEmpty) 'q': q,
          'page': page,
        },
      );
      return Paged.fromJson(res.data!, Appointment.fromJson);
    });
  }

  Future<void> cancel(int id) async {
    await apiCall(() => _dio.patch<void>('/appointments/$id/cancel'));
  }

  Future<void> reschedule(int id, DateTime date, String slotTime) async {
    await apiCall(
      () => _dio.patch<void>(
        '/appointments/$id/reschedule',
        data: {'date': apiDate(date), 'slotTime': slotTime},
      ),
    );
  }

  Future<void> setStatus(int id, AppointmentStatus status) async {
    await apiCall(
      () => _dio.patch<void>(
        '/appointments/$id/status',
        data: {'status': status.api},
      ),
    );
  }

  Future<List<QueueItem>> queue(DateTime date) {
    return apiCall(() async {
      final res = await _dio.get<List<dynamic>>(
        '/doctor/queue',
        queryParameters: {'date': apiDate(date)},
      );
      return [
        for (final e in res.data!)
          QueueItem.fromJson(e as Map<String, dynamic>),
      ];
    });
  }
}
