import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'api_constants.dart';

class DioFactory {
  static Dio? _dio;

  static Future<Dio> getDio() async {
    if (_dio != null) return _dio!;

    final prefs = await SharedPreferences.getInstance();

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = prefs.getString(AppConstants.jwtTokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) {
          // Log error details for debugging
          // ignore: avoid_print
          print('DIO ERROR: ${error.response?.statusCode} - ${error.message}');
          handler.next(error);
        },
      ),
    );

    return _dio!;
  }

  // Call this after login to update auth header immediately
  static void setToken(String token) {
    _dio?.options.headers['Authorization'] = 'Bearer $token';
  }

  // Call on logout
  static void clearToken() {
    _dio?.options.headers.remove('Authorization');
  }
}
