class CommentModel {
  final int? id;
  final String articleId;
  final int? userId;
  final String username;
  final String? userAvatar;
  final String content;
  final String? createdAt;
  final int? parentId;

  CommentModel({
    this.id,
    required this.articleId,
    this.userId,
    required this.username,
    this.userAvatar,
    required this.content,
    this.createdAt,
    this.parentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'article_id': articleId,
      'user_id': userId,
      'username': username,
      'user_avatar': userAvatar,
      'content': content,
      'parent_id': parentId,
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    };
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'],
      articleId: json['article_id'],
      userId: json['user_id'],
      username: json['username'],
      userAvatar: json['user_avatar'],
      content: json['content'],
      createdAt: json['created_at'],
      parentId: json['parent_id'],
    );
  }
}
