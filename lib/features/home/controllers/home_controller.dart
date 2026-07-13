import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/providers/api_providers.dart';
import '../../../core/models/article_model.dart';
import '../../../core/services/database_service.dart';

part 'home_controller.g.dart';

@riverpod
class HomeCategory extends _$HomeCategory {
  @override
  String build() => 'top';

  void setCategory(String category) {
    state = category;
  }
}

@riverpod
class HomeArticles extends _$HomeArticles {
  String? _nextPage;
  bool _isLoadingMore = false;

  @override
  FutureOr<List<ArticleModel>> build() async {
    final category = ref.watch(homeCategoryProvider);
    final repository = ref.watch(newsRepositoryProvider);
    final dbService = DatabaseService();
    final feedType = 'home_$category';

    // 1. Lấy dữ liệu từ Local Cache trước để hiển thị ngay lập tức (Offline-First)
    final cachedArticles = await dbService.getCachedArticles(feedType);

    // 2. Gọi API ngầm để cập nhật dữ liệu mới
    _fetchAndUpdate(repository, dbService, category, feedType);

    // 3. Trả về cache nếu có, nếu không thì bắt buộc phải đợi API
    if (cachedArticles.isNotEmpty) {
      return cachedArticles;
    } else {
      try {
        final response = await repository.getTopArticles(category: category);
        _nextPage = response.nextPage;
        
        List<ArticleModel> processedArticles = response.articles;
        if (category == 'top') {
          processedArticles = await _prioritizeFavoriteCategory(processedArticles, dbService);
        }

        await dbService.cacheArticles(feedType, processedArticles);
        return processedArticles;
      } catch (e) {
        throw Exception('Không có dữ liệu ngoại tuyến. Vui lòng kiểm tra kết nối mạng.');
      }
    }
  }

  // Hàm sắp xếp ưu tiên chuyên mục yêu thích lên đầu
  Future<List<ArticleModel>> _prioritizeFavoriteCategory(List<ArticleModel> articles, DatabaseService dbService) async {
    final favoriteCategory = await dbService.getTopFavoriteCategory();
    if (favoriteCategory == null) return articles;
    
    final List<ArticleModel> favList = [];
    final List<ArticleModel> otherList = [];
    
    for (var article in articles) {
      if (article.category?.toLowerCase() == favoriteCategory.toLowerCase()) {
        favList.add(article);
      } else {
        otherList.add(article);
      }
    }
    
    return [...favList, ...otherList];
  }

  // Hàm ngầm tải dữ liệu từ mạng và cập nhật cache
  Future<void> _fetchAndUpdate(repository, DatabaseService dbService, String category, String feedType) async {
    try {
      final response = await repository.getTopArticles(category: category);
      _nextPage = response.nextPage;
      
      List<ArticleModel> processedArticles = response.articles;
      if (category == 'top') {
        processedArticles = await _prioritizeFavoriteCategory(processedArticles, dbService);
      }

      await dbService.cacheArticles(feedType, processedArticles);
      
      // Chỉ cập nhật state (UI) nếu không bị dispose
      state = AsyncValue.data(processedArticles);
    } catch (e) {
      // Bỏ qua lỗi mạng, giao diện vẫn đang hiển thị dữ liệu cache bình thường
    }
  }

  // Hàm refresh để kéo xuống tải lại tin
  Future<void> refresh() async {
    final previousData = state.value; // Lưu lại dữ liệu cũ trước khi refresh
    state = const AsyncValue.loading();
    
    try {
      final category = ref.read(homeCategoryProvider);
      final dbService = DatabaseService();
      final feedType = 'home_$category';
      final repository = ref.read(newsRepositoryProvider);
      
      final response = await repository.getTopArticles(category: category);
      _nextPage = response.nextPage;
      
      List<ArticleModel> processedArticles = response.articles;
      if (category == 'top') {
        processedArticles = await _prioritizeFavoriteCategory(processedArticles, dbService);
      }

      // Cập nhật lại cache
      await dbService.cacheArticles(feedType, processedArticles);
      
      state = AsyncValue.data(processedArticles);
    } catch (e) {
      // Nếu có lỗi mạng khi kéo refresh, phục hồi lại dữ liệu cũ để tránh sập giao diện
      if (previousData != null && previousData.isNotEmpty) {
        state = AsyncValue.data(previousData);
      } else {
        state = AsyncValue.error(
          Exception('Không có kết nối mạng.'), 
          StackTrace.current,
        );
      }
    }
  }

  // Hàm load more khi cuộn xuống cuối
  Future<void> loadMore() async {
    if (_isLoadingMore || _nextPage == null) return;
    
    _isLoadingMore = true;
    final currentArticles = state.value ?? [];
    
    try {
      final category = ref.read(homeCategoryProvider);
      final repository = ref.read(newsRepositoryProvider);
      final response = await repository.getTopArticles(category: category, page: _nextPage);
      _nextPage = response.nextPage;
      
      state = AsyncValue.data([...currentArticles, ...response.articles]);
    } catch (e) {
      // Bỏ qua lỗi load more
    } finally {
      _isLoadingMore = false;
    }
  }
}
