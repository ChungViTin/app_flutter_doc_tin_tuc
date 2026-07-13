import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../auth/controllers/auth_controller.dart';
import '../widgets/comments_bottom_sheet.dart';
import '../../saved/controllers/saved_articles_controller.dart';
import '../../../core/services/database_service.dart';
import '../../../core/widgets/app_network_image.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  ConsumerState<ArticleDetailScreen> createState() =>
      _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  double _fontSizeMultiplier = 1.0;

  @override
  void initState() {
    super.initState();
    // Ghi nhận hành vi xem bài viết để cá nhân hóa
    final category = widget.article['category'];
    if (category != null) {
      DatabaseService().trackCategoryView(category);
    }
    // Ghi nhận vào lịch sử đọc
    DatabaseService().addToHistory(widget.article);
  }

  void _showLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yêu cầu đăng nhập'),
        content: const Text(
          'Bạn cần đăng nhập để sử dụng tính năng lưu bài viết.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/login');
            },
            child: const Text('Đăng nhập ngay'),
          ),
        ],
      ),
    );
  }

  void _showComments(BuildContext context, Map<String, dynamic> article) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(
        articleId: (article['article_id'] ?? article['id'] ?? '').toString(),
      ),
    );
  }

  void _showFontSizeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: theme.colorScheme.surfaceContainerHighest, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kích thước chữ',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${(_fontSizeMultiplier * 100).toInt()}%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.format_size, size: 16, color: theme.colorScheme.onSurfaceVariant),
                      Expanded(
                        child: Slider(
                          value: _fontSizeMultiplier,
                          min: 0.8,
                          max: 1.4,
                          divisions: 4,
                          activeColor: theme.colorScheme.primary,
                          inactiveColor: theme.colorScheme.surfaceContainerHighest,
                          onChanged: (value) {
                            setModalState(() {
                              _fontSizeMultiplier = value;
                            });
                            setState(() {
                              _fontSizeMultiplier = value;
                            });
                          },
                        ),
                      ),
                      Icon(Icons.format_size, size: 28, color: theme.colorScheme.primary),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
                    ),
                    child: Text(
                      'Văn bản mẫu để kiểm tra kích thước chữ.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 16 * _fontSizeMultiplier,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);

    final String articleId = (article['article_id'] ?? article['id'] ?? '')
        .toString();
    final isSavedAsync = ref.watch(isArticleSavedProvider(articleId));

    // Xử lý lấy nội dung thông minh:
    // API miễn phí thường trả về "ONLY AVAILABLE IN PAID PLANS" ở trường content.
    // Lọc bỏ dòng này và ưu tiên lấy description nếu content bị khóa.
    String rawContent = article['content']?.toString() ?? '';
    String rawDescription = article['description']?.toString() ?? '';

    String contentText = "";

    if (rawContent.isNotEmpty &&
        !rawContent.contains("ONLY AVAILABLE IN PAID PLANS")) {
      contentText = rawContent;
    } else if (rawDescription.isNotEmpty &&
        !rawDescription.contains("ONLY AVAILABLE IN PAID PLANS")) {
      contentText = rawDescription;
    } else {
      contentText =
          "Nội dung chi tiết của bài viết này hiện chưa khả dụng trên ứng dụng. Vui lòng nhấn vào nguồn tin để đọc bản đầy đủ.";
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: MediaQuery(
        // Vô hiệu hóa TextScaler toàn cầu để trang chi tiết sử dụng logic chỉnh chữ riêng biệt
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: CustomScrollView(
          slivers: [
            // AppBar với ảnh nền
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: theme.scaffoldBackgroundColor,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: const Text(
                'Tin tức & Blog',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              centerTitle: true,
              flexibleSpace: FlexibleSpaceBar(
                background: AppNetworkImage(
                  imageUrl: article['image'] ?? article['imageUrl'],
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Nội dung bài viết
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tags
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        article['category'] ?? 'General',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      article['title'] ?? '',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        height: 1.2,
                        fontSize: (theme.textTheme.displayLarge?.fontSize ?? 34) *
                            _fontSizeMultiplier,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Author & Meta info
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: CachedNetworkImageProvider(
                            article['avatar'] ??
                                'https://via.placeholder.com/150',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            article['author'] ?? 'Tác giả',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            '•',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          article['publishedAt'] ?? 'Gần đây',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Content
                    Text(
                      contentText,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        height: 1.6,
                        fontSize: (theme.textTheme.bodyLarge?.fontSize ?? 18) *
                            _fontSizeMultiplier,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Nút mở WebView
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final String url =
                              article['url'] ?? article['link'] ?? '';
                          if (url.isNotEmpty) {
                            context.push('/webview', extra: {
                              'url': url,
                              'title': article['title'] ?? 'Nguồn tin',
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Không tìm thấy liên kết bài viết')),
                            );
                          }
                        },
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Đọc bản đầy đủ trên website'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 120), // Khoảng trống cho Bottom Nav
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Floating Bottom Navigation Bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                isSavedAsync.value == true
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
              color: isSavedAsync.value == true
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              onPressed: () async {
                // Kiểm tra đăng nhập
                if (authState.user == null) {
                  _showLoginDialog(context);
                  return;
                }

                try {
                  await ref
                      .read(savedArticlesProvider.notifier)
                      .toggleSave(article);
                  final isNowSaved = !isSavedAsync
                      .value!; // Đảo ngược state hiện tại để làm message
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isNowSaved ? 'Đã lưu bài viết.' : 'Đã bỏ lưu bài viết.',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Có lỗi xảy ra khi lưu bài viết'),
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              color: theme.colorScheme.onSurfaceVariant,
              onPressed: () {
                if (authState.user == null) {
                  _showLoginDialog(context);
                } else {
                  _showComments(context, article);
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              color: theme.colorScheme.onSurfaceVariant,
              onPressed: () {
                final String link = article['url'] ?? article['link'] ?? '';
                final String title = article['title'] ?? 'Bài viết hay';
                if (link.isNotEmpty) {
                  Share.share('$title\nĐọc thêm tại: $link');
                } else {
                  Share.share(title);
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.format_size),
              color: theme.colorScheme.primary, // Nổi bật
              onPressed: () => _showFontSizeSelector(context),
            ),
          ],
        ),
      ),
    );
  }
}
