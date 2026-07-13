import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/article_model.dart';
import 'api_service.dart';

class NewsResponse {
  final List<ArticleModel> articles;
  final String? nextPage;

  NewsResponse({required this.articles, this.nextPage});
}

class NewsRepository {
  final ApiService _apiService;

  NewsRepository(this._apiService);

  bool get _useMock => dotenv.env['USE_MOCK_API'] == 'true';

  Future<NewsResponse> getTopArticles({String category = 'top', String? page}) async {
    if (_useMock) {
      // Trả về dữ liệu giả lập
      return NewsResponse(articles: _getMockArticles(), nextPage: null);
    }

    try {
      final response = await _apiService.getTopNews(category: category, page: page);
      final List results = response.data['results'] ?? [];
      final String? nextPage = response.data['nextPage'];
      
      final articles = results.map((e) => ArticleModel.fromNewsData(e)).toList();
      return NewsResponse(articles: articles, nextPage: nextPage);
    } catch (e) {
      // Để lỗi mạng lọt ra ngoài, HomeController sẽ tự bắt lấy và sử dụng SQLite Cache thay vì chèn tin giả
      rethrow;
    }
  }

  Future<List<ArticleModel>> searchArticles(String query) async {
    if (_useMock) {
      return _getMockArticles().where((a) => a.title.contains(query)).toList();
    }

    try {
      final response = await _apiService.searchNews(query);
      final List results = response.data['results'] ?? [];
      return results.map((e) => ArticleModel.fromNewsData(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  List<ArticleModel> _getMockArticles() {
    return [
      ArticleModel(
        id: '1',
        title: 'The Future of AI in Financial Markets',
        author: 'Alex Rivera',
        category: 'AI',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDwBqrILcrshIGrRWXZlQFUkQrG4ww2TX12Ol0UK9fPi404K6YMzJdJQE_7BBKEyYPiy7sP2jruIY_fJXVSyLq7vVK1GhDGaX_Ee5EpBGWTqcrk9_sW3Q0_YzFetTmCyPdi575UPrZcKGO7kSdeasNNzUWznEqSSzWthI8eQQg0WUt63dkJID8gKeL5Dyyl-CtZny2kFa9iLeFVY5AT-6ht28CFjMh1j-HadZFyzj2o0SX3A9sdaXJs8dS2q4_Z_VA3djRdS2fqfPM',
      ),
      ArticleModel(
        id: '2',
        title: 'Minimalist Architecture: Structural Honesty',
        author: 'Sarah Chen',
        category: 'Design',
        imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDrDgt71lkUgDnQu4pbFRCroC0CfvOPTc77zVPg5pmwUp_yawtYmnuX3M0Tmi0-ivFuiccpxUp2dYNE5NLkh7aqsQS63t_gy8NZ1BlR_0XhghwoOsUnjrLgQrbj8jXUsfSz3l9Hj9aZhtj5qI-uUv85777NHkT5UJ8gENPN-jpmmi22t51qch3TWGY5muB-R4gKApsR6lg-6yZf5SP7TbQqxiiIrkPpthAJxUHQstnkW9pNUkHaVfvhHvy0t4vz14d5BeRZCnxfvZE',
      ),
    ];
  }
}
