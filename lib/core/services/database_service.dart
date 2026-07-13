import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/article_model.dart';

class DatabaseService {
  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "news_app.db");

    return await openDatabase(
      path,
      version: 7, // Nâng version lên 7 để thêm bảng reading_history
      onCreate: _createTables,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE category_preferences(
              category TEXT PRIMARY KEY,
              view_count INTEGER DEFAULT 0
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE comments(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              article_id TEXT NOT NULL,
              user_id INTEGER,
              username TEXT NOT NULL,
              user_avatar TEXT,
              content TEXT NOT NULL,
              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
              FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
            )
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE cached_articles(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              feed_type TEXT NOT NULL,
              article_id TEXT NOT NULL,
              title TEXT NOT NULL,
              content TEXT,
              description TEXT,
              author TEXT,
              image TEXT,
              category TEXT,
              url TEXT,
              published_at TEXT,
              cached_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
          ''');
        }
        if (oldVersion < 5) {
          await db.execute('ALTER TABLE comments ADD COLUMN parent_id INTEGER DEFAULT NULL');
        }
        if (oldVersion < 6) {
          await db.execute('''
            CREATE TABLE notifications(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              article_id TEXT NOT NULL,
              is_read INTEGER DEFAULT 0,
              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
              FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
            )
          ''');
        }
        if (oldVersion < 7) {
          await db.execute('''
            CREATE TABLE reading_history(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              article_id TEXT NOT NULL,
              title TEXT NOT NULL,
              author TEXT,
              image TEXT,
              category TEXT,
              url TEXT,
              read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
          ''');
        }
      },
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // ... các bảng cũ giữ nguyên
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        email TEXT UNIQUE,
        avatar TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE session(
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE saved_articles(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        article_id TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT,
        author TEXT,
        image TEXT,
        category TEXT,
        url TEXT,
        saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE category_preferences(
        category TEXT PRIMARY KEY,
        view_count INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE comments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        article_id TEXT NOT NULL,
        user_id INTEGER,
        username TEXT NOT NULL,
        user_avatar TEXT,
        content TEXT NOT NULL,
        parent_id INTEGER DEFAULT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE cached_articles(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        feed_type TEXT NOT NULL,
        article_id TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT,
        description TEXT,
        author TEXT,
        image TEXT,
        category TEXT,
        url TEXT,
        published_at TEXT,
        cached_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        article_id TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reading_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        article_id TEXT NOT NULL,
        title TEXT NOT NULL,
        author TEXT,
        image TEXT,
        category TEXT,
        url TEXT,
        read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  // --- QUẢN LÝ LỊCH SỬ ĐỌC ---

  Future<void> addToHistory(Map<String, dynamic> article) async {
    final db = await database;
    
    // Nếu bài báo đã tồn tại trong lịch sử, xóa cái cũ để cái mới nhất lên đầu
    await db.delete('reading_history', where: 'article_id = ?', whereArgs: [article['article_id'] ?? article['id']]);

    await db.insert('reading_history', {
      'article_id': (article['article_id'] ?? article['id']).toString(),
      'title': article['title'] ?? '',
      'author': article['author'] ?? '',
      'image': article['image'] ?? article['imageUrl'] ?? '',
      'category': article['category'] ?? '',
      'url': article['url'] ?? '',
    });

    // Giới hạn lịch sử chỉ lưu 50 bài gần nhất để tiết kiệm bộ nhớ
    await db.execute('''
      DELETE FROM reading_history 
      WHERE id NOT IN (
        SELECT id FROM reading_history 
        ORDER BY read_at DESC 
        LIMIT 50
      )
    ''');
  }

  Future<List<Map<String, dynamic>>> getReadingHistory() async {
    final db = await database;
    return await db.query('reading_history', orderBy: 'read_at DESC');
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('reading_history');
  }

  // --- CÁ NHÂN HÓA ---
  
  // Tăng số lần xem chuyên mục
  Future<void> trackCategoryView(String category) async {
    final db = await database;
    await db.rawInsert('''
      INSERT INTO category_preferences(category, view_count) 
      VALUES(?, 1) 
      ON CONFLICT(category) DO UPDATE SET view_count = view_count + 1
    ''', [category]);
  }

  // Lấy chuyên mục được xem nhiều nhất
  Future<String?> getTopFavoriteCategory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'category_preferences',
      orderBy: 'view_count DESC',
      limit: 1,
    );
    if (maps.isNotEmpty && (maps.first['view_count'] as int) >= 3) {
      // Chỉ cá nhân hóa nếu đã xem ít nhất 3 lần để đảm bảo tính chính xác
      return maps.first['category'] as String;
    }
    return null;
  }

  // Lấy ID người dùng đang đăng nhập (nếu có)
  Future<int?> _getCurrentUserId() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('session', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return maps.first['user_id'] as int;
    }
    return null;
  }

  // --- QUẢN LÝ BÀI VIẾT ĐÃ LƯU ---

  Future<bool> isArticleSaved(String articleId) async {
    final db = await database;
    final userId = await _getCurrentUserId();
    
    List<Map<String, dynamic>> maps;
    if (userId != null) {
      maps = await db.query('saved_articles', where: 'article_id = ? AND user_id = ?', whereArgs: [articleId, userId]);
    } else {
      // Nếu chưa đăng nhập, tạm cho phép lưu offline nặc danh
      maps = await db.query('saved_articles', where: 'article_id = ? AND user_id IS NULL', whereArgs: [articleId]);
    }
    
    return maps.isNotEmpty;
  }

  Future<void> saveArticle(Map<String, dynamic> article) async {
    final db = await database;
    final userId = await _getCurrentUserId();

    // Lấy nội dung để lưu: Ưu tiên content, nếu không có thì lấy description
    // Lọc bỏ thông báo "ONLY AVAILABLE IN PAID PLANS" của API
    String rawContent = article['content']?.toString() ?? '';
    String rawDescription = article['description']?.toString() ?? '';
    
    String contentToSave = "";
    if (rawContent.isNotEmpty && !rawContent.contains("ONLY AVAILABLE IN PAID PLANS")) {
      contentToSave = rawContent;
    } else {
      contentToSave = rawDescription;
    }

    await db.insert(
      'saved_articles',
      {
        'article_id': (article['article_id'] ?? article['id']).toString(),
        'title': article['title'] ?? '',
        'content': contentToSave,
        'author': article['author'] ?? '',
        'image': article['image'] ?? article['imageUrl'] ?? '',
        'category': article['category'] ?? '',
        'url': article['url'] ?? '',
        'user_id': userId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> unsaveArticle(String articleId) async {
    final db = await database;
    final userId = await _getCurrentUserId();

    if (userId != null) {
      await db.delete('saved_articles', where: 'article_id = ? AND user_id = ?', whereArgs: [articleId, userId]);
    } else {
      await db.delete('saved_articles', where: 'article_id = ? AND user_id IS NULL', whereArgs: [articleId]);
    }
  }

  Future<List<Map<String, dynamic>>> getSavedArticles() async {
    final db = await database;
    final userId = await _getCurrentUserId();

    if (userId != null) {
      return await db.query('saved_articles', where: 'user_id = ?', whereArgs: [userId], orderBy: 'saved_at DESC');
    } else {
      return await db.query('saved_articles', where: 'user_id IS NULL', orderBy: 'saved_at DESC');
    }
  }

  // --- OFFLINE CACHE BÀI VIẾT ---
  
  Future<void> cacheArticles(String feedType, List<ArticleModel> articles) async {
    final db = await database;
    
    // Sử dụng batch để lưu danh sách nhanh hơn
    final batch = db.batch();
    
    // Xóa cache cũ của chuyên mục này
    batch.delete('cached_articles', where: 'feed_type = ?', whereArgs: [feedType]);
    
    // Thêm cache mới
    for (var article in articles) {
      batch.insert('cached_articles', {
        'feed_type': feedType,
        'article_id': article.id,
        'title': article.title,
        'content': article.content,
        'description': article.description,
        'author': article.author,
        'image': article.imageUrl,
        'category': article.category,
        'url': article.url,
        'published_at': article.publishedAt,
      });
    }
    
    await batch.commit(noResult: true);
  }

  Future<List<ArticleModel>> getCachedArticles(String feedType) async {
    final db = await database;
    final maps = await db.query(
      'cached_articles',
      where: 'feed_type = ?',
      whereArgs: [feedType],
      orderBy: 'id ASC' // Sắp xếp theo thứ tự chèn (tức là thứ tự từ API)
    );
    
    return maps.map((map) => ArticleModel.fromMap(map)).toList();
  }

  Future<Map<String, dynamic>?> getArticleById(String articleId) async {
    final db = await database;
    
    // Check saved_articles first
    final List<Map<String, dynamic>> saved = await db.query(
      'saved_articles',
      where: 'article_id = ?',
      whereArgs: [articleId],
      limit: 1,
    );
    if (saved.isNotEmpty) {
      // Đảm bảo convert khóa sang string và map tương thích
      final map = Map<String, dynamic>.from(saved.first);
      map['id'] = map['article_id']; // Đồng bộ key id
      return map;
    }
    
    // Check cached_articles
    final List<Map<String, dynamic>> cached = await db.query(
      'cached_articles',
      where: 'article_id = ?',
      whereArgs: [articleId],
      limit: 1,
    );
    if (cached.isNotEmpty) {
      final map = Map<String, dynamic>.from(cached.first);
      map['id'] = map['article_id']; // Đồng bộ key id
      return map;
    }
    
    return null;
  }
}
