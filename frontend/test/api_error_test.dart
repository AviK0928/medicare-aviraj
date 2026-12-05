import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicare_app/core/api/api_error.dart';

void main() {
  final options = RequestOptions(path: '/x');

  test('reads the backend error shape', () {
    final e = ApiError.from(
      DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 400,
          data: {
            'message': 'Validation failed',
            'fieldErrors': {'email': 'must be a well-formed email address'},
          },
        ),
      ),
    );
    expect(e.status, 400);
    expect(e.message, 'Validation failed');
    expect(e.fieldErrors['email'], isNotNull);
  });

  test('no response means the server is unreachable', () {
    final e = ApiError.from(DioException(requestOptions: options));
    expect(e.status, isNull);
    expect(e.message, 'Cannot reach the server');
  });
}
