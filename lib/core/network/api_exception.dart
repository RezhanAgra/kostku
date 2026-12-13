import 'package:dio/dio.dart';

/// Error yang sudah ramah pengguna; dipakai di seluruh lapisan UI.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Koneksi timeout. Coba lagi.');
      case DioExceptionType.connectionError:
        return ApiException('Tidak ada koneksi internet.');
      default:
        final data = e.response?.data;
        final serverMsg = data is Map ? data['message'] as String? : null;
        return ApiException(
          serverMsg ?? 'Terjadi kesalahan. Coba lagi.',
          statusCode: e.response?.statusCode,
        );
    }
  }

  @override
  String toString() => message;
}
