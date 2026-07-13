class NotificationModel {
  final int? id;
  final int userId;
  final String title;
  final String body;
  final String articleId;
  final bool isRead;
  final String? createdAt;

  NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.articleId,
    this.isRead = false,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'article_id': articleId,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      body: json['body'],
      articleId: json['article_id'],
      isRead: json['is_read'] == 1,
      createdAt: json['created_at'],
    );
  }
}
