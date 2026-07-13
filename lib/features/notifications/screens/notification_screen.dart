import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/providers/database_providers.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/notification_controller.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {

  @override
  void initState() {
    super.initState();
    _requestNotificationPermission();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationControllerProvider.notifier).loadNotifications();
    });
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      await Permission.notification.request();
    }
  }

  Future<void> _handleNotificationTap(NotificationModel notification) async {
    if (!notification.isRead && notification.id != null) {
      await ref.read(notificationControllerProvider.notifier).markAsRead(notification.id!);
    }

    try {
      final dbService = ref.read(databaseServiceProvider);
      final articleMap = await dbService.getArticleById(notification.articleId);
      
      if (articleMap != null) {
        context.push('/article', extra: articleMap);
      } else {
        context.push('/article', extra: {
          'article_id': notification.articleId,
          'id': notification.articleId,
          'title': 'Bài viết',
          'content': 'Nội dung chi tiết của bài viết này hiện chưa khả dụng.',
        });
      }
    } catch (e) {
      debugPrint('Error navigating to article: $e');
    }
  }

  String _formatTime(String? createdAtStr) {
    if (createdAtStr == null) return 'Vừa xong';
    try {
      String dateStr = createdAtStr;
      if (!dateStr.contains('Z') && !dateStr.contains('T') && !dateStr.contains('+')) {
        dateStr = '${dateStr.replaceFirst(' ', 'T')}Z';
      }
      final parsedDate = DateTime.parse(dateStr).toLocal();
      final difference = DateTime.now().difference(parsedDate);
      
      if (difference.inMinutes < 1) return 'Vừa xong';
      if (difference.inMinutes < 60) return '${difference.inMinutes} phút trước';
      if (difference.inHours < 24) return '${difference.inHours} giờ trước';
      if (difference.inDays < 7) return '${difference.inDays} ngày trước';
      return '${parsedDate.day}/${parsedDate.month}';
    } catch (e) {
      return 'Gần đây';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    final notificationState = ref.watch(notificationControllerProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: theme.colorScheme.onSurface,
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Thông Báo',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (user != null && notificationState.notifications.any((n) => !n.isRead))
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: 'Đánh dấu tất cả đã đọc',
              onPressed: () {
                ref.read(notificationControllerProvider.notifier).markAllAsRead();
              },
            ),
          if (user != null && notificationState.notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Xóa tất cả thông báo',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Xóa tất cả?'),
                    content: const Text('Bạn có chắc chắn muốn xóa toàn bộ thông báo không?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(notificationControllerProvider.notifier).clearAllNotifications();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: user == null
          ? Center(
              child: Text(
                'Vui lòng đăng nhập để xem thông báo.',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          : notificationState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : notificationState.notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 80,
                            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Bạn chưa có thông báo nào',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      itemCount: notificationState.notifications.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final notification = notificationState.notifications[index];
                        return _buildNotificationCard(theme, notification);
                      },
                    ),
    );
  }

  Widget _buildNotificationCard(ThemeData theme, NotificationModel notification) {
    return InkWell(
      onTap: () => _handleNotificationTap(notification),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        color: notification.isRead ? Colors.transparent : theme.colorScheme.primaryContainer.withOpacity(0.1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: notification.isRead ? theme.colorScheme.surfaceContainerHigh : theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.reply_all,
                size: 20,
                color: notification.isRead ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(notification.createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!notification.isRead)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: theme.colorScheme.error.withOpacity(0.8),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    if (notification.id != null) {
                      ref.read(notificationControllerProvider.notifier).deleteNotification(notification.id!);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
