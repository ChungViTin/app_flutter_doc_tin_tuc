import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class UserRepository {
  final DatabaseService _dbService;

  UserRepository(this._dbService);

  // Đăng ký người dùng
  Future<UserModel?> register(String username, String password, {String? email, String? avatarPath}) async {
    final db = await _dbService.database;
    try {
      final user = UserModel(
        username: username, 
        password: password, 
        email: email,
        avatar: avatarPath,
      );
      final id = await db.insert(
        'users',
        user.toJson(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
      return UserModel(
        id: id, 
        username: username, 
        password: password, 
        email: email,
        avatar: avatarPath,
      );
    } catch (e) {
      // Lỗi trùng username & password
      return null;
    }
  }

  // Đăng nhập
  Future<UserModel?> login(String username, String password) async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (maps.isNotEmpty) {
      final user = UserModel.fromJson(maps.first);
      // Lưu session
      await _saveSession(user.id!);
      return user;
    }
    return null;
  }

  // Đăng nhập bằng Google (Giả lập cho báo cáo & demo đồ án)
  Future<UserModel?> loginWithGoogle(String email, String displayName, String avatarUrl) async {
    final db = await _dbService.database;
    final username = email.split('@').first;

    // 1. Kiểm tra xem email này đã tồn tại trong database chưa
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    UserModel user;
    if (maps.isEmpty) {
      // Đăng ký mới nếu chưa tồn tại
      user = UserModel(
        username: username,
        password: 'google_oauth_dummy_pass',
        email: email,
        avatar: avatarUrl,
      );
      final id = await db.insert(
        'users',
        user.toJson(),
      );
      user = UserModel(
        id: id,
        username: username,
        password: 'google_oauth_dummy_pass',
        email: email,
        avatar: avatarUrl,
      );
    } else {
      user = UserModel.fromJson(maps.first);
    }

    // 2. Lưu session đăng nhập
    await _saveSession(user.id!);
    return user;
  }

  // Đăng xuất
  Future<void> logout() async {
    final db = await _dbService.database;
    await db.delete('session'); // Xóa toàn bộ session
  }

  // Lấy người dùng đang đăng nhập
  Future<UserModel?> getCurrentUser() async {
    final db = await _dbService.database;
    final List<Map<String, dynamic>> sessionMaps = await db.query('session', limit: 1);
    
    if (sessionMaps.isNotEmpty) {
      final userId = sessionMaps.first['user_id'];
      final List<Map<String, dynamic>> userMaps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      if (userMaps.isNotEmpty) {
        return UserModel.fromJson(userMaps.first);
      }
    }
    return null;
  }

  // Lưu session nội bộ
  Future<void> _saveSession(int userId) async {
    final db = await _dbService.database;
    await db.delete('session'); // Clear session cũ
    await db.insert('session', {'id': 1, 'user_id': userId});
  }

  // Cập nhật thông tin người dùng
  Future<bool> updateUser(UserModel user) async {
    final db = await _dbService.database;
    try {
      final count = await db.update(
        'users',
        user.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('Error updating user: $e');
      return false;
    }
  }

  // Đổi mật khẩu
  Future<String?> changePassword(int userId, String oldPassword, String newPassword) async {
    final db = await _dbService.database;
    try {
      // 1. Kiểm tra mật khẩu cũ
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'id = ? AND password = ?',
        whereArgs: [userId, oldPassword],
      );

      if (maps.isEmpty) {
        return 'Mật khẩu hiện tại không chính xác';
      }

      // 2. Cập nhật mật khẩu mới
      await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [userId],
      );
      return null; // Thành công
    } catch (e) {
      return 'Có lỗi xảy ra: $e';
    }
  }

  // Đặt lại mật khẩu bằng Email (Quên mật khẩu)
  Future<bool> resetPasswordByEmail(String email, String newPassword) async {
    final db = await _dbService.database;
    try {
      final count = await db.update(
        'users',
        {'password': newPassword},
        where: 'email = ?',
        whereArgs: [email],
      );
      return count > 0;
    } catch (e) {
      debugPrint('Error resetting password: $e');
      return false;
    }
  }
}
