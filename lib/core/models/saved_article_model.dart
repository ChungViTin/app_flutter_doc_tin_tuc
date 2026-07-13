class SavedArticleModel {
  final int? id; // ID tự tăng của SQLite
  final String articleId; // ID của bài báo thật (hoặc URL nếu không có ID)
  final String title;
  final String? content;
  final String? author;
  final String? image;
  final String? category;
  final String? url;
  final String? savedAt;
  final int? userId; // Bài báo này được lưu bởi ai

  SavedArticleModel({
    this.id,
    required this.articleId,
    required this.title,
    this.content,
    this.author,
    this.image,
    this.category,
    this.url,
    this.savedAt,
    this.userId,
  });

  factory SavedArticleModel.fromJson(Map<String, dynamic> json) {
    return SavedArticleModel(
      id: json['id'],
      articleId: json['article_id'],
      title: json['title'],
      content: json['content'],
      author: json['author'],
      image: json['image'],
      category: json['category'],
      url: json['url'],
      savedAt: json['saved_at'],
      userId: json['user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'article_id': articleId,
      'title': title,
      'content': content,
      'author': author,
      'image': image,
      'category': category,
      'url': url,
      if (savedAt != null) 'saved_at': savedAt,
      if (userId != null) 'user_id': userId,
    };
  }
}
