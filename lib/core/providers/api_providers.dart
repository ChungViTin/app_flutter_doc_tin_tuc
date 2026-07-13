import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/news_repository.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return NewsRepository(apiService);
});
