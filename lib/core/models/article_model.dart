class ArticleModel {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? author;
  final String? imageUrl;
  final String? url;
  final String? category;
  final String? publishedAt;

  ArticleModel({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.author,
    this.imageUrl,
    this.url,
    this.category,
    this.publishedAt,
  });

  // Map từ NewsData.io
  factory ArticleModel.fromNewsData(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['article_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      content: json['content'],
      author: (json['creator'] as List?)?.join(', ') ?? 'Unknown',
      imageUrl: json['image_url'],
      url: json['link'],
      category: () {
        final categories = json['category'] as List?;
        if (categories == null || categories.isEmpty) return 'General';
        // Ưu tiên hiển thị danh mục chuyên sâu (như technology, sports...) thay vì nhãn chung 'top'
        final realCategory = categories.firstWhere(
          (c) => c.toString().toLowerCase() != 'top',
          orElse: () => categories[0],
        );
        return realCategory.toString();
      }(),
      publishedAt: json['pubDate'],
    );
  }

  // Map từ SQLite hoặc Map thông thường
  factory ArticleModel.fromMap(Map<String, dynamic> map) {
    return ArticleModel(
      id: (map['article_id'] ?? map['id'] ?? '').toString(),
      title: map['title'] ?? '',
      description: map['description'],
      content: map['content'],
      author: map['author'],
      imageUrl: map['image'] ?? map['imageUrl'],
      url: map['url'],
      category: map['category'],
      publishedAt: map['publishedAt'] ?? map['published_at'],
    );
  }

  // Chuyển sang Map để truyền qua GoRouter extra hoặc lưu DB
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'author': author,
      'image': imageUrl,
      'url': url,
      'category': category,
      'publishedAt': publishedAt,
    };
  }
}
