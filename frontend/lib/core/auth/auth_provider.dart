import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:medicare_app/core/api/api_client.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/auth/user.dart';

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  static const _storage = FlutterSecureStorage();

  late final ApiClient api = ApiClient(
    tokenProvider: () => _token,
    onUnauthorized: logout,
  );

  String? _token;
  AppUser? _user;
  bool _ready = false;
  String? _restoreError;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get ready => _ready;
  String? get restoreError => _restoreError;

  Future<void> restore() async {
    _restoreError = null;
    notifyListeners();
    _token ??= await _storage.read(key: _tokenKey);
    if (_token != null) {
      try {
        final res = await apiCall(
          () => api.dio.get<Map<String, dynamic>>('/me'),
        );
        _user = AppUser.fromJson(res.data!);
      } on ApiError catch (e) {
        if (e.status == null) {
          _restoreError = e.message;
          notifyListeners();
          return;
        }
        await _clear();
      }
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password, Role role) {
    return _authenticate('/auth/login', {
      'email': email,
      'password': password,
      'role': role.name.toUpperCase(),
    });
  }

  Future<void> register(Map<String, String> body) {
    return _authenticate('/auth/register', body);
  }

  Future<void> logout() async {
    await _clear();
    notifyListeners();
  }

  Future<void> refreshUser() async {
    final res = await apiCall(() => api.dio.get<Map<String, dynamic>>('/me'));
    _user = AppUser.fromJson(res.data!);
    notifyListeners();
  }

  Future<void> _authenticate(String path, Map<String, String> body) async {
    final res = await apiCall(
      () => api.dio.post<Map<String, dynamic>>(path, data: body),
    );
    final data = res.data!;
    _token = data['token'] as String;
    _user = AppUser.fromJson(data['user'] as Map<String, dynamic>);
    await _storage.write(key: _tokenKey, value: _token);
    notifyListeners();
  }

  Future<void> _clear() async {
    _token = null;
    _user = null;
    await _storage.delete(key: _tokenKey);
  }
}
