import 'package:dio/dio.dart';

/// A user-facing error with a code and message, derived from API/network errors.
class Failure implements Exception {
  final String code;
  final String message;

  const Failure(this.code, this.message);

  /// Maps a DioException (or generic error) to a Failure, extracting the
  /// backend's `{ "error": { code, message } }` envelope when present.
  factory Failure.fromDio(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is Map) {
        final e = data['error'] as Map;
        return Failure(
          (e['code'] ?? 'ERROR').toString(),
          (e['message'] ?? 'เกิดข้อผิดพลาด').toString(),
        );
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return const Failure('TIMEOUT', 'การเชื่อมต่อหมดเวลา');
        case DioExceptionType.connectionError:
          return const Failure('NETWORK', 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้');
        default:
          return const Failure('ERROR', 'เกิดข้อผิดพลาด ลองใหม่อีกครั้ง');
      }
    }
    return Failure('ERROR', error.toString());
  }

  @override
  String toString() => message;
}
