import 'package:sqflite/sqflite.dart';
import '../models/saved_article_model.dart';
import 'database_service.dart';

class ArticleRepository {
  final DatabaseService _dbService;

  ArticleRepository(this._dbService);

  // Lưu bài viết
  Future<int> saveArticle(SavedArticleModel article) async {
    final db = await _dbService.database;
    return await db.insert(
      'saved_articles',
      article.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Xóa bài viết khỏi danh sách đã lưu
  Future<void> deleteArticle(String articleId, int userId) async {
    final db = await _dbService.database;
    await db.delete(
      'saved_articles',
      where: 'article_id = ? AND user_id = ?',
      whereArgs: [articleId, userId],
    );
  }

  // Lấy danh sách bài viết đã lưu của User
  Future<List<SavedArticleModel>> getSavedArticles(int userId) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'saved_articles',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'saved_at DESC', // Mới nhất lên trên
    );

    return List.generate(maps.length, (i) {
      return SavedArticleModel.fromJson(maps[i]);
    });
  }

  // Kiểm tra xem bài viết đã được lưu chưa
  Future<bool> isArticleSaved(String articleId, int userId) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'saved_articles',
      where: 'article_id = ? AND user_id = ?',
      whereArgs: [articleId, userId],
      limit: 1,
    );
    return maps.isNotEmpty;
  }
}
