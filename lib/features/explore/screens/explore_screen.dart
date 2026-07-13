import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/search_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/widgets/app_network_image.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final searchState = ref.watch(searchControllerProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: GestureDetector(
            onTap: () => context.push('/settings'),
            child: UserAvatar(
              radius: 16,
              avatarPath: ref.watch(authControllerProvider).user?.avatar,
            ),
          ),
        ),
        title: Text(
          'Khám phá',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar Component (Cố định ở trên)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: _buildSearchBar(theme),
          ),
          
          Expanded(
            child: searchState.query.isNotEmpty 
              ? _buildSearchResults(theme, searchState)
              : _buildDefaultView(theme),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.surfaceContainerHighest),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: 1,
          elevation: 0,
          backgroundColor: theme.scaffoldBackgroundColor,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 1),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 10, letterSpacing: 1),
          onTap: (index) {
            if (index == 0) {
              context.go('/');
            } else if (index == 2) {
              context.go('/saved');
            } else if (index == 3) {
              context.go('/settings');
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_filled), label: 'TRANG CHỦ'),
            BottomNavigationBarItem(icon: Icon(Icons.search), activeIcon: Icon(Icons.search), label: 'KHÁM PHÁ'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), activeIcon: Icon(Icons.bookmark), label: 'ĐÃ LƯU'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'CÀI ĐẶT'),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultView(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chủ đề phổ biến',
            style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _buildPopularCategories(theme),
        ],
      ),
    );
  }

  Widget _buildSearchResults(ThemeData theme, SearchState state) {
    if (state.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text('No results found for "${state.query}"', style: theme.textTheme.bodyLarge),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: state.results.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final article = state.results[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppNetworkImage(
              imageUrl: article.imageUrl,
              width: 60,
              height: 60,
            ),
          ),
          title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${article.category} • ${article.author}', style: theme.textTheme.labelSmall),
          onTap: () => context.push('/article', extra: article.toMap()),
        );
      },
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: TextField(
        controller: _searchController,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        autocorrect: true,
        enableSuggestions: true,
        onChanged: (value) => ref.read(searchControllerProvider.notifier).search(value),
        onSubmitted: (value) => ref.read(searchControllerProvider.notifier).search(value),
        decoration: InputDecoration(
          hintText: 'Tìm kiếm tin tức, chủ đề...',
          hintStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
          suffixIcon: _searchController.text.isNotEmpty 
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  ref.read(searchControllerProvider.notifier).clearSearch();
                },
              )
            : IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPopularCategories(ThemeData theme) {
    final categories = [
      {'name': 'Công nghệ', 'slug': 'technology'},
      {'name': 'Khoa học', 'slug': 'science'},
      {'name': 'Thể thao', 'slug': 'sports'},
      {'name': 'Kinh doanh', 'slug': 'business'},
      {'name': 'Sức khỏe', 'slug': 'health'},
      {'name': 'Giải trí', 'slug': 'entertainment'},
      {'name': 'Du lịch', 'slug': 'tourism'},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: categories.map((cat) {
        return GestureDetector(
          onTap: () {
            context.push('/category', extra: {
              'category': cat['slug'],
              'categoryName': cat['name'],
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              cat['name']!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

}
