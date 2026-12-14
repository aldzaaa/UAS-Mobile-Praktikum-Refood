import 'package:dio/dio.dart';

/// Error API yang sudah berisi pesan siap tampil (bahasa Indonesia).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;

  /// Detail validasi per field dari Laravel (422), mis. {"email": ["Email sudah terdaftar."]}.
  final Map<String, dynamic>? errors;

  factory ApiException.fromDio(DioException e) {
    final status = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'Server terlalu lama merespons. Periksa koneksi dan pastikan server ReFood berjalan.',
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'Tidak bisa terhubung ke server. Pastikan Laravel berjalan dan alamat API sesuai perangkat.',
        );
      case DioExceptionType.cancel:
        return ApiException('Permintaan dibatalkan.');
      default:
        break;
    }

    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return ApiException(
        data['message'] as String,
        statusCode: status,
        errors: data['errors'] is Map
            ? Map<String, dynamic>.from(data['errors'] as Map)
            : null,
      );
    }

    if (status == 404) {
      return ApiException(
        'Data atau endpoint tidak ditemukan.',
        statusCode: status,
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        'Terjadi kesalahan di server ($status).',
        statusCode: status,
      );
    }
    return ApiException('Terjadi kesalahan jaringan.', statusCode: status);
  }

  @override
  String toString() => message;
}

/// Menjalankan request Dio dan mengubah semua kegagalan menjadi [ApiException].
Future<T> guard<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  } on FormatException {
    throw ApiException('Respons server tidak sesuai format yang diharapkan.');
  } on TypeError {
    // Mis. server mengirim HTML (URL salah) padahal diharapkan JSON.
    throw ApiException('Respons server tidak sesuai format yang diharapkan.');
  }
}
