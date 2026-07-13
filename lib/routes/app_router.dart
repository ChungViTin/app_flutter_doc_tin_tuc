import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/home/screens/home_screen.dart';
import '../features/article_detail/screens/article_detail_screen.dart';
import '../features/explore/screens/explore_screen.dart';
import '../features/saved/screens/saved_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/auth/screens/login_screen.dart'; 
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/controllers/auth_controller.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/change_password_screen.dart';
import '../features/settings/screens/help_support_screen.dart';
import '../features/settings/screens/storage_settings_screen.dart';
import '../features/settings/screens/font_size_settings_screen.dart';
import '../features/settings/screens/reading_history_screen.dart';
import '../features/notifications/screens/notification_screen.dart';
import '../features/article_detail/screens/article_webview_screen.dart';
import '../features/explore/screens/category_articles_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/article',
        name: 'article_detail',
        builder: (context, state) {
          final article = state.extra as Map<String, dynamic>;
          return ArticleDetailScreen(article: article);
        },
      ),
      GoRoute(
        path: '/explore',
        name: 'explore',
        builder: (context, state) => const ExploreScreen(),
      ),
      GoRoute(
        path: '/saved',
        name: 'saved',
        builder: (context, state) => const SavedScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/change-password',
        name: 'change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/help-support',
        name: 'help-support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/storage-settings',
        name: 'storage-settings',
        builder: (context, state) => const StorageSettingsScreen(),
      ),
      GoRoute(
        path: '/font-size-settings',
        name: 'font-size-settings',
        builder: (context, state) => const FontSizeSettingsScreen(),
      ),
      GoRoute(
        path: '/reading-history',
        name: 'reading-history',
        builder: (context, state) => const ReadingHistoryScreen(),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
      GoRoute(
        path: '/webview',
        name: 'webview',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ArticleWebViewScreen(
            url: extra['url'] as String,
            title: extra['title'] as String,
          );
        },
      ),
      GoRoute(
        path: '/category',
        name: 'category',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return CategoryArticlesScreen(
            category: extra['category'] as String,
            categoryName: extra['categoryName'] as String,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
});
