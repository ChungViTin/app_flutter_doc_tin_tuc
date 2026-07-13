import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/database_service.dart';

part 'saved_articles_controller.g.dart';

@riverpod
class SavedArticles extends _$SavedArticles {
  @override
  FutureOr<List<Map<String, dynamic>>> build() async {
    return _fetchSavedArticles();
  }

  Future<List<Map<String, dynamic>>> _fetchSavedArticles() async {
    final dbService = DatabaseService();
    return await dbService.getSavedArticles();
  }

  Future<void> toggleSave(Map<String, dynamic> article) async {
    final dbService = DatabaseService();
    // Ưu tiên 'article_id' trước vì dữ liệu từ DB (saved_articles) có trường 'id' là khóa chính nội bộ
    final articleId = (article['article_id'] ?? article['id']).toString();

    // Lưu lại trạng thái cũ để revert nếu lỗi
    final previousState = state;

    // Optimistic UI update
    final isSaved = await dbService.isArticleSaved(articleId);

    try {
      if (isSaved) {
        await dbService.unsaveArticle(articleId);
      } else {
        await dbService.saveArticle(article);
      }

      // Update state with new data from DB
      state = AsyncValue.data(await _fetchSavedArticles());
    } catch (e) {
      // Revert if error
      state = previousState;
      rethrow;
    }
  }

  Future<bool> isSaved(String articleId) async {
    final dbService = DatabaseService();
    return await dbService.isArticleSaved(articleId);
  }
}

// Cung cấp một Stream hoặc Future Provider để UI dễ subscribe cho 1 article cụ thể
@riverpod
Future<bool> isArticleSaved(IsArticleSavedRef ref, String articleId) async {
  final dbService = DatabaseService();
  // Xem thay đổi từ SavedArticles list để update UI
  ref.watch(savedArticlesProvider);
  return await dbService.isArticleSaved(articleId);
}
