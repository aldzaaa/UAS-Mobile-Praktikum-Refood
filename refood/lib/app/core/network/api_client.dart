import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Satu instance Dio untuk seluruh app: base URL, timeout, header JSON, dan token Bearer otomatis.
class ApiClient {
  ApiClient(this._tokens, this._preferences, {this.onUnauthorized}) {
    final savedUrl = canChangeServer
        ? _preferences.getString(_serverKey)
        : null;
    dio = Dio(
      BaseOptions(
        baseUrl: normalizeServerAddress(savedUrl ?? '') ?? ApiConstants.baseUrl,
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
  final SharedPreferences _preferences;
  static const _serverKey = 'android_demo_api_url';

  static bool get canChangeServer =>
      kDebugMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String? normalizeServerAddress(String address) {
    final input = address.trim();
    if (RegExp(r'\s').hasMatch(input)) return null;
    final uri = Uri.tryParse(input);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.port < 1 ||
        uri.port > 65535) {
      return null;
    }

    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    return uri.replace(path: path.isEmpty ? '/api' : path).toString();
  }

  String get baseUrl => dio.options.baseUrl;

  Future<void> setServerAddress(String address) async {
    final normalized = normalizeServerAddress(address);
    if (!canChangeServer || normalized == null) {
      throw ApiException('Alamat server tidak valid.');
    }
    if (normalized == baseUrl) return;

    if (_tokens.hasToken && !await _tokens.clear()) {
      throw ApiException('Sesi lama gagal dihapus. Coba lagi.');
    }
    if (!await _preferences.setString(_serverKey, normalized)) {
      throw ApiException('Alamat server gagal disimpan.');
    }
    dio.options.baseUrl = normalized;
  }

  /// Dipanggil saat token ditolak server (401) di luar proses login/register/logout.
  final VoidCallback? onUnauthorized;

  late final Dio dio;
}
