import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_flutter_doc_tin_tuc/core/themes/app_theme.dart';
import 'package:app_flutter_doc_tin_tuc/routes/app_router.dart';
import 'package:app_flutter_doc_tin_tuc/core/providers/theme_controller.dart';
import 'package:app_flutter_doc_tin_tuc/core/providers/font_size_controller.dart';
import 'package:app_flutter_doc_tin_tuc/core/services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalNotificationService.initialize(); // Khởi tạo thông báo
  await dotenv.load(fileName: ".env");
  
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final fontSizeScale = ref.watch(fontSizeControllerProvider);

    return MaterialApp.router(
      title: 'News DTT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(fontSizeScale),
          ),
          child: child!,
        );
      },
    );
  }
}
