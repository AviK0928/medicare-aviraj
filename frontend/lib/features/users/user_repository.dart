import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/core/auth/user.dart';
import 'package:medicare_app/features/users/models/user_details.dart';

class UserRepository {
  UserRepository(this._dio);

  final Dio _dio;

  Future<UserDetails> _send(String method, String path, [Object? body]) {
    return apiCall(() async {
      final res = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(method: method),
      );
      return UserDetails.fromJson(res.data!);
    });
  }

  Future<Paged<UserDetails>> list({
    required Role role,
    String q = '',
    bool? active,
    int page = 0,
  }) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/admin/users',
        queryParameters: {
          'role': role.name.toUpperCase(),
          if (q.isNotEmpty) 'q': q,
          'active': ?active,
          'page': page,
        },
      );
      return Paged.fromJson(res.data!, UserDetails.fromJson);
    });
  }

  Future<UserDetails> create(Map<String, dynamic> body) =>
      _send('POST', '/admin/users', body);

  Future<UserDetails> update(int id, Map<String, dynamic> body) =>
      _send('PUT', '/admin/users/$id', body);

  Future<UserDetails> setActive(int id, bool active) =>
      _send('PATCH', '/admin/users/$id/active', {'active': active});

  Future<UserDetails> me() => _send('GET', '/me');

  Future<UserDetails> updateMe(Map<String, dynamic> body) =>
      _send('PUT', '/me', body);

  Future<UserDetails> updatePatientProfile(Map<String, dynamic> body) =>
      _send('PUT', '/me/patient-profile', body);

  Future<UserDetails> updateDoctorProfile(Map<String, dynamic> body) =>
      _send('PUT', '/me/doctor-profile', body);

  Future<void> changePassword(String current, String next) async {
    await apiCall(
      () => _dio.put<void>(
        '/me/password',
        data: {'currentPassword': current, 'newPassword': next},
      ),
    );
  }
}
