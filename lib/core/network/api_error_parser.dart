import 'package:dio/dio.dart';

class ApiErrorParser {
  static String parse(
    dynamic error, {
    String? fallback,
    Map<int, String>? statusMessages,
  }) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null && statusMessages != null) {
        final mapped = statusMessages[statusCode];
        if (mapped != null) return mapped;
      }

      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (data is String && data.trim().isNotEmpty) {
        return data;
      }

      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'لا يمكن الاتصال بالسيرفر. تأكد من تشغيل الباك اند.';
      }
    }

    return fallback ?? 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }
}
