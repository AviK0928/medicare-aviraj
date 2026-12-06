import 'package:dio/dio.dart';

class ApiClient {
  ApiClient({required this.tokenProvider, required this.onUnauthorized}) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = tokenProvider();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final isAuthCall = error.requestOptions.path.startsWith('/auth/');
          if (error.response?.statusCode == 401 && !isAuthCall) {
            onUnauthorized();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final baseUrl = Uri.base
      .resolve(
        const String.fromEnvironment(
          'API_URL',
          defaultValue: 'http://localhost:8080/api',
        ),
      )
      .toString();

  final String? Function() tokenProvider;
  final void Function() onUnauthorized;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
}
