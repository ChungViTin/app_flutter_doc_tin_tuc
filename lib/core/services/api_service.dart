import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final Dio _dio = Dio();
  
  // Base URLs
  final String _newsDataBaseUrl = 'https://newsdata.io/api/1/news';
  final String _newsApiBaseUrl = 'https://newsapi.org/v2';

  ApiService() {
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  // Lấy danh sách tin tức từ NewsData.io
  Future<Response> getTopNews({String category = 'top', String? page}) async {
    final apiKey = dotenv.env['NEWS_DATA_API_KEY'];
    
    final queryParams = {
      'apikey': apiKey,
      'category': category,
      'language': 'vi', // Chỉ lấy tin tiếng Việt
      'country': 'vi',  // Chỉ lấy tin tức tại Việt Nam
    };
    
    if (page != null) {
      queryParams['page'] = page;
    }
    
    try {
      return await _dio.get(
        _newsDataBaseUrl,
        queryParameters: queryParams,
      );
    } on DioException {
      rethrow;
    }
  }

  // Tìm kiếm tin tức
  Future<Response> searchNews(String query) async {
    final apiKey = dotenv.env['NEWS_DATA_API_KEY'];
    
    try {
      return await _dio.get(
        _newsDataBaseUrl,
        queryParameters: {
          'apikey': apiKey,
          'q': query,
          'language': 'vi', // Tìm kiếm tin tiếng Việt
        },
      );
    } on DioException {
      rethrow;
    }
  }
}
