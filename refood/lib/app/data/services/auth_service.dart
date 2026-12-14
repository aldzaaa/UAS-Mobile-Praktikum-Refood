import 'package:dio/dio.dart';

import '../../core/network/api_exception.dart';
import '../models/user_model.dart';

/// Hasil login/register: user (+role) dan token Sanctum.
class AuthResult {
  AuthResult({required this.user, required this.token});
  final UserModel user;
  final String token;
}

/// Respons sukses Laravel: { "success": true, "message": "...", "data": {...} }
class AuthService {
  AuthService(this._dio);
  final Dio _dio;

  Future<AuthResult> login(String email, String password) =>
      _authenticate('/login', {'email': email, 'password': password});

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) => _authenticate('/register', {
    'name': name,
    'email': email,
    'phone': phone,
    'password': password,
    'role': role,
  });

  /// GET /api/user — dipakai splash untuk memvalidasi token yang tersimpan.
  Future<UserModel> me() => guard(() async {
    final res = await _dio.get('/user');
    final data = res.data['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  });

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
  }) => guard(() async {
    final res = await _dio.put('/user', data: {'name': name, 'phone': phone});
    final data = res.data['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  });

  Future<void> logout() => guard(() async {
    await _dio.post('/logout');
  });

  Future<AuthResult> _authenticate(String path, Map<String, dynamic> body) =>
      guard(() async {
        final res = await _dio.post(path, data: body);
        final data = res.data['data'] as Map<String, dynamic>;
        return AuthResult(
          user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
          token: data['token'] as String,
        );
      });
}
