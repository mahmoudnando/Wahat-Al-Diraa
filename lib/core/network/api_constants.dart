import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;

    if (kIsWeb) return 'http://localhost:5086/api';

    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:5086/api'
        : 'http://localhost:5086/api';
  }
}
