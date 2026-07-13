import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/api_providers.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/models/article_model.dart';

class CategoryArticlesScreen extends ConsumerWidget {
  final String category;
  final String categoryName;

  const CategoryArticlesScreen({
    super.key,
    required this.category,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final repository = ref.watch(newsRepositoryProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          categoryName,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: repository.getTopArticles(category: category.toLowerCase()),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final response = snapshot.data;
          final articles = response?.articles ?? [];

          if (articles.isEmpty) {
            return const Center(child: Text('Không có bài viết nào trong chuyên mục này.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: articles.length,
            separatorBuilder: (context, index) => const Divider(height: 32),
            itemBuilder: (context, index) {
              final article = articles[index];
              return _buildArticleItem(context, theme, article);
            },
          );
        },
      ),
    );
  }

  Widget _buildArticleItem(BuildContext context, ThemeData theme, ArticleModel article) {
    return InkWell(
      onTap: () => context.push('/article', extra: article.toMap()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  article.author ?? 'Ẩn danh',
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 80,
              height: 80,
              child: AppNetworkImage(imageUrl: article.imageUrl),
            ),
          ),
        ],
      ),
    );
  }
}
