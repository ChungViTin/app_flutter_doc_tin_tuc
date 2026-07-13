import '../models/comment_model.dart';
import 'database_service.dart';

class CommentRepository {
  final DatabaseService _dbService;

  CommentRepository(this._dbService);

  // Thêm bình luận mới
  Future<int> addComment(CommentModel comment) async {
    final db = await _dbService.database;
    return await db.insert('comments', comment.toJson());
  }

  // Lấy danh sách bình luận của một bài báo
  Future<List<CommentModel>> getComments(String articleId) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'comments',
      where: 'article_id = ?',
      whereArgs: [articleId],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return CommentModel.fromJson(maps[i]);
    });
  }

  // Xóa bình luận (nếu cần)
  Future<void> deleteComment(int id) async {
    final db = await _dbService.database;
    await db.delete('comments', where: 'id = ?', whereArgs: [id]);
  }
}
