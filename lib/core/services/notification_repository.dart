import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';
import 'database_service.dart';
import '../providers/database_providers.dart';

class NotificationRepository {
  final DatabaseService _dbService;

  NotificationRepository(this._dbService);

  Future<int> addNotification(NotificationModel notification) async {
    final db = await _dbService.database;
    return await db.insert('notifications', notification.toJson());
  }

  Future<List<NotificationModel>> getNotifications(int userId) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return NotificationModel.fromJson(maps[i]);
    });
  }

  Future<void> markAsRead(int notificationId) async {
    final db = await _dbService.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
  }

  Future<void> markAllAsRead(int userId) async {
    final db = await _dbService.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> deleteNotification(int id) async {
    final db = await _dbService.database;
    await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllNotifications(int userId) async {
    final db = await _dbService.database;
    await db.delete(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return NotificationRepository(dbService);
});
