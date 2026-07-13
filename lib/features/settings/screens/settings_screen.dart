import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/providers/theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final themeMode = ref.watch(themeControllerProvider);
    
    // Kiểm tra xem hiện tại đang là dark mode hay không
    final isDarkMode = themeMode == ThemeMode.dark || 
                       (themeMode == ThemeMode.system && MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Cài đặt',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Section
            const SizedBox(height: 24),
            _buildProfileSection(context, theme, user),
            const SizedBox(height: 32),

            // Settings List Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSettingsItem(
                      theme,
                      icon: Icons.person_outline,
                      title: 'Tài khoản',
                      onTap: () {
                        if (user != null) {
                          context.push('/profile');
                        } else {
                          context.push('/login');
                        }
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.dark_mode_outlined,
                      title: 'Chế độ tối',
                      trailing: Switch(
                        value: isDarkMode,
                        activeColor: theme.colorScheme.primary,
                        onChanged: (value) {
                          ref.read(themeControllerProvider.notifier).toggleTheme(value);
                        },
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.sd_storage_outlined,
                      title: 'Dung lượng bộ nhớ tạm',
                      onTap: () => context.push('/storage-settings'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.format_size,
                      title: 'Kích thước chữ',
                      onTap: () => context.push('/font-size-settings'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.history,
                      title: 'Lịch sử đọc',
                      onTap: () => context.push('/reading-history'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.notifications_none,
                      title: 'Thông báo',
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSettingsItem(
                      theme,
                      icon: Icons.help_outline,
                      title: 'Trợ giúp & Hỗ trợ',
                      onTap: () => context.push('/help-support'),
                    ),
                  ],
                ),
              ),
            ),

            // Log Out Action
            if (user != null) ...[
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextButton(
                  onPressed: () {
                    ref.read(authControllerProvider.notifier).logout();
                    context.go('/');
                  },
                  child: Text(
                    'ĐĂNG XUẤT',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.surfaceContainerHighest),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: 3,
          elevation: 0,
          backgroundColor: theme.scaffoldBackgroundColor,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 1),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 10, letterSpacing: 1),
          onTap: (index) {
            if (index == 0) context.go('/');
            if (index == 1) context.go('/explore');
            if (index == 2) context.go('/saved');
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_filled), label: 'TRANG CHỦ'),
            BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search), label: 'KHÁM PHÁ'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), activeIcon: Icon(Icons.bookmark), label: 'ĐÃ LƯU'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'CÀI ĐẶT'),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, ThemeData theme, dynamic user) {
    if (user == null) {
      return Column(
        children: [
          const UserAvatar(radius: 48, defaultIcon: Icons.person_outline),
          const SizedBox(height: 16),
          Text(
            'Bạn chưa đăng nhập',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 180,
            child: ElevatedButton(
              onPressed: () => context.push('/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text(
                'Đăng nhập ngay',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        UserAvatar(
          radius: 48,
          avatarPath: user.avatar,
        ),
        const SizedBox(height: 16),
        Text(
          user.username ?? 'Người dùng',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.email ?? '',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem(
    ThemeData theme, {
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge,
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
