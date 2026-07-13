import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConstants {
  static const String _useMockApi = 'USE_MOCK_API';
  static const String _newsDataApiKey = 'NEWS_DATA_API_KEY';
  static const String _newsApiKey = 'NEWS_API_KEY';

  /// Kiểm tra xem ứng dụng có đang dùng Mock API hay không
  static bool get useMockApi {
    final value = dotenv.env[_useMockApi]?.toLowerCase();
    return value == 'true';
  }

  /// Lấy API Key của NewsData.io
  static String get newsDataApiKey {
    return dotenv.env[_newsDataApiKey] ?? '';
  }

  /// Lấy API Key của NewsAPI
  static String get newsApiKey {
    return dotenv.env[_newsApiKey] ?? '';
  }
}
