import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import '../services/user_repository.dart';
import '../services/article_repository.dart';
import '../services/comment_repository.dart';
import '../services/notification_repository.dart';

// Provider cho DatabaseService (Singleton)
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

// Provider cho UserRepository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return UserRepository(dbService);
});

// Provider cho ArticleRepository
final articleRepositoryProvider = Provider<ArticleRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return ArticleRepository(dbService);
});

// Provider cho CommentRepository
final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return CommentRepository(dbService);
});

// Provider cho NotificationRepository
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return NotificationRepository(dbService);
});
