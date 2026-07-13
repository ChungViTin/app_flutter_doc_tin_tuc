import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../../core/models/comment_model.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/local_notification_service.dart';

class CommentsBottomSheet extends ConsumerStatefulWidget {
  final String articleId;
  const CommentsBottomSheet({super.key, required this.articleId});

  @override
  ConsumerState<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends ConsumerState<CommentsBottomSheet> {
  final _commentController = TextEditingController();
  List<CommentModel> _comments = [];
  bool _isLoading = true;

  // Trạng thái phục vụ phản hồi bình luận
  int? _replyingToCommentId;
  int? _replyingToUserId;
  String? _replyingToUsername;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    final comments = await ref.read(commentRepositoryProvider).getComments(widget.articleId);
    if (mounted) {
      setState(() {
        _comments = comments;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    // Kiểm tra kết nối mạng trước khi bình luận
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isEmpty || result[0].rawAddress.isEmpty) {
        throw Exception();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng kết nối mạng để bình luận.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      return;
    }

    final newComment = CommentModel(
      articleId: widget.articleId,
      userId: user.id,
      username: user.username,
      userAvatar: user.avatar,
      content: content,
      parentId: _replyingToCommentId, // Đính kèm parent_id nếu đang ở chế độ trả lời
    );

    await ref.read(commentRepositoryProvider).addComment(newComment);
    
    // Nếu đây là phản hồi và không phải tự trả lời chính mình, gửi thông báo cho chủ nhân bình luận gốc
    if (_replyingToUserId != null && _replyingToUserId != user.id) {
      final notification = NotificationModel(
        userId: _replyingToUserId!,
        title: 'Có người trả lời bình luận của bạn',
        body: '${user.username} đã trả lời: $content',
        articleId: widget.articleId,
      );
      await ref.read(notificationRepositoryProvider).addNotification(notification);
      
      // Đẩy thông báo ra ngoài hệ thống
      await LocalNotificationService.showNotification(
        id: DateTime.now().millisecond,
        title: notification.title,
        body: notification.body,
        payload: widget.articleId,
      );
    }
    
    _commentController.clear();
    setState(() {
      _replyingToCommentId = null;
      _replyingToUserId = null;
      _replyingToUsername = null;
    });
    
    _loadComments();
  }

  // Tách bình luận cha
  List<CommentModel> get _topLevelComments {
    return _comments.where((c) => c.parentId == null).toList();
  }

  // Lấy danh sách phản hồi cho một bình luận cha (sắp xếp theo thời gian tăng dần - cũ trước)
  List<CommentModel> _getRepliesFor(int parentId) {
    final replies = _comments.where((c) => c.parentId == parentId).toList();
    replies.sort((a, b) {
      final aTime = a.createdAt ?? '';
      final bTime = b.createdAt ?? '';
      return aTime.compareTo(bTime);
    });
    return replies;
  }

  // Định dạng thời gian
  String _formatTime(String? createdAtStr) {
    if (createdAtStr == null) return 'Vừa xong';
    try {
      String dateStr = createdAtStr;
      if (!dateStr.contains('Z') && !dateStr.contains('T') && !dateStr.contains('+')) {
        dateStr = '${dateStr.replaceFirst(' ', 'T')}Z';
      }
      final parsedDate = DateTime.parse(dateStr).toLocal();
      final difference = DateTime.now().difference(parsedDate);
      
      if (difference.inMinutes < 1) {
        return 'Vừa xong';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} phút trước';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} giờ trước';
      } else {
        return '${parsedDate.day}/${parsedDate.month}';
      }
    } catch (e) {
      return 'Gần đây';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bình luận (${_comments.length})',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),

          // Comments List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _topLevelComments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có bình luận nào. Hãy là người đầu tiên!',
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _topLevelComments.length,
                        itemBuilder: (context, index) {
                          final parentComment = _topLevelComments[index];
                          final replies = _getRepliesFor(parentComment.id!);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Bình luận gốc
                              _buildCommentItem(theme, parentComment, isReply: false),
                              
                              // Các phản hồi thụt lề
                              if (replies.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 36, top: 8, bottom: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: replies.map((reply) {
                                      return _buildCommentItem(theme, reply, isReply: true);
                                    }).toList(),
                                  ),
                                ),
                              const Divider(height: 24),
                            ],
                          );
                        },
                      ),
          ),

          // Banner báo đang trả lời
          if (_replyingToCommentId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              child: Row(
                children: [
                  Icon(Icons.reply, size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đang trả lời @$_replyingToUsername',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyingToCommentId = null;
                        _replyingToUserId = null;
                        _replyingToUsername = null;
                      });
                    },
                    child: Icon(Icons.close, size: 16, color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),

          // Input field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                UserAvatar(radius: 20, avatarPath: user?.avatar),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: _replyingToCommentId != null ? 'Viết phản hồi...' : 'Viết bình luận...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    maxLines: null,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.send, color: theme.colorScheme.primary),
                  onPressed: _submitComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(ThemeData theme, CommentModel comment, {required bool isReply}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(radius: isReply ? 14 : 18, avatarPath: comment.userAvatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment.username,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: isReply ? 13 : 14,
                      ),
                    ),
                    Text(
                      _formatTime(comment.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.4,
                    fontSize: isReply ? 13 : 14,
                  ),
                ),
                
                // Nút "Trả lời" (Chỉ hiện cho bình luận gốc, không hiện cho phản hồi để tránh nested vô tận)
                if (!isReply) ...[
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyingToCommentId = comment.id;
                        _replyingToUserId = comment.userId;
                        _replyingToUsername = comment.username;
                      });
                    },
                    child: Text(
                      'Trả lời',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension ThemeExt on ThemeData {
  Color get surfaceAlpha => colorScheme.surface;
}
