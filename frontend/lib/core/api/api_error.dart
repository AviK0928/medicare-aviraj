import 'package:dio/dio.dart';

class ApiError implements Exception {
  ApiError(this.status, this.message, [this.fieldErrors = const {}]);

  final int? status;
  final String message;
  final Map<String, String> fieldErrors;

  factory ApiError.from(Object error) {
    if (error is ApiError) return error;
    if (error is! DioException) return ApiError(null, 'Something went wrong');
    final res = error.response;
    final data = res?.data;
    if (res == null) return ApiError(null, 'Cannot reach the server');
    if (data is Map && data['message'] is String) {
      final raw = data['fieldErrors'];
      final fields = <String, String>{};
      if (raw is Map) raw.forEach((k, v) => fields['$k'] = '$v');
      return ApiError(res.statusCode, data['message'] as String, fields);
    }
    return ApiError(res.statusCode, 'Request failed (${res.statusCode})');
  }

  @override
  String toString() => message;
}

Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } catch (e) {
    throw ApiError.from(e);
  }
}
