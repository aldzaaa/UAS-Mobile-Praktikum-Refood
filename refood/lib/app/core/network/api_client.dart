import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// Satu instance Dio untuk seluruh app: base URL, timeout, header JSON, dan token Bearer otomatis.
class ApiClient {
  ApiClient(this._tokens, {this.onUnauthorized}) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        // Accept: application/json penting agar Laravel selalu membalas JSON (bukan redirect HTML).
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokens.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          const authPaths = ['/login', '/register', '/logout'];
          final isAuthCall = authPaths.contains(e.requestOptions.path);
          final token = _tokens.token;
          if (e.response?.statusCode == 401 &&
              !isAuthCall &&
              token != null &&
              e.requestOptions.headers['Authorization'] == 'Bearer $token') {
            await _tokens.clear();
            if (!_tokens.hasToken) onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );

    if (kDebugMode) {
      // Body sengaja tidak di-log (berisi password & token).
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
        ),
      );
    }
  }

  final TokenStorage _tokens;

  /// Dipanggil saat token ditolak server (401) di luar proses login/register/logout.
  final VoidCallback? onUnauthorized;

  late final Dio dio;
}
