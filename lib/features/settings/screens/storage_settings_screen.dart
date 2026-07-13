import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../core/providers/database_providers.dart';

class StorageSettingsScreen extends ConsumerStatefulWidget {
  const StorageSettingsScreen({super.key});

  @override
  ConsumerState<StorageSettingsScreen> createState() =>
      _StorageSettingsScreenState();
}

class _StorageSettingsScreenState extends ConsumerState<StorageSettingsScreen> {
  String _cacheSize = "0 MB";
  String _dbSize = "0 KB";
  int _savedCount = 0;
  bool _isClearing = false;

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    // 1. Tính toán dung lượng database
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final dbPath = p.join(documentsDirectory.path, "news_app.db");
    final dbFile = File(dbPath);
    if (await dbFile.exists()) {
      final size = await dbFile.length();
      setState(() {
        _dbSize = "${(size / 1024).toStringAsFixed(1)} KB";
      });
    }

    // 2. Lấy số lượng bài viết đã lưu
    final savedArticles = await ref
        .read(databaseServiceProvider)
        .getSavedArticles();
    setState(() {
      _savedCount = savedArticles.length;
    });

    // 3. Tính toán dung lượng cache một cách chính xác hơn
    double totalSizeInBytes = 0;

    // Quét thư mục tạm (Thường chứa ảnh cache)
    final tempDir = await getTemporaryDirectory();
    totalSizeInBytes += await _getDirectorySize(tempDir);

    // Quét thư mục ApplicationSupport (Đôi khi CacheManager lưu ở đây trên một số nền tảng)
    final supportDir = await getApplicationSupportDirectory();
    totalSizeInBytes += await _getDirectorySize(supportDir);

    setState(() {
      _cacheSize =
          "${(totalSizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB";
    });
  }

  // Hàm hỗ trợ tính dung lượng thư mục
  Future<double> _getDirectorySize(Directory dir) async {
    double size = 0;
    try {
      if (await dir.exists()) {
        await for (var entity in dir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            size += await entity.length();
          }
        }
      }
    } catch (e) {
      debugPrint('Error calculating size for ${dir.path}: $e');
    }
    return size;
  }

  Future<void> _clearCache() async {
    setState(() => _isClearing = true);
    try {
      // Xóa cache của CacheManager
      await DefaultCacheManager().emptyCache();

      // Xóa thủ công thư mục tạm để đảm bảo sạch sẽ hoàn toàn
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        tempDir.listSync().forEach((entity) {
          if (entity is File) entity.deleteSync();
          if (entity is Directory) entity.deleteSync(recursive: true);
        });
      }
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    }

    await _loadStorageInfo();
    if (mounted) {
      setState(() => _isClearing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã giải phóng bộ nhớ thành công')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Dung lượng lưu trữ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Header: Total usage visualization
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Column(
                children: [
                  Text(
                    _cacheSize,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const Text(
                    'Đang sử dụng',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),

            // Details List
            _buildStorageItem(
              theme,
              icon: Icons.image_outlined,
              title: 'Bộ nhớ đệm hình ảnh',
              subtitle: 'Các hình ảnh đã tải về để xem nhanh hơn',
              value: _cacheSize,
              actionText: 'Dọn dẹp',
              onAction: _isClearing ? null : _clearCache,
            ),
            const Divider(height: 32),
            _buildStorageItem(
              theme,
              icon: Icons.bookmark_outline,
              title: 'Bài viết đã lưu',
              subtitle: 'Dữ liệu văn bản các bài viết đọc offline',
              value: '$_savedCount bài viết',
              actionText: 'Xem danh sách',
              onAction: () => context.go('/saved'),
            ),
            const Divider(height: 32),
            _buildStorageItem(
              theme,
              icon: Icons.storage_outlined,
              title: 'Dữ liệu hệ thống',
              subtitle: 'Cấu hình ứng dụng và lịch sử',
              value: _dbSize,
              actionText: '', // Không cho xóa DB trực tiếp
              onAction: null,
            ),

            const SizedBox(height: 48),
            // Tips
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.amber),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Dọn dẹp bộ nhớ đệm sẽ không làm mất các bài viết bạn đã lưu.',
                      style: TextStyle(fontSize: 13, color: Colors.amber),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageItem(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required String actionText,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        if (actionText.isNotEmpty)
          TextButton(onPressed: onAction, child: Text(actionText)),
      ],
    );
  }
}
