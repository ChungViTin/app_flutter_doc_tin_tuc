import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/font_size_controller.dart';

class FontSizeSettingsScreen extends ConsumerWidget {
  const FontSizeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fontSizeScale = ref.watch(fontSizeControllerProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        title: const Text('Kích thước chữ'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xem trước',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Tiêu đề tin tức mẫu',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: (theme.textTheme.headlineSmall?.fontSize ?? 24) * fontSizeScale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Đây là nội dung mô tả tin tức để bạn có thể xem trước kích thước chữ sẽ hiển thị như thế nào trên toàn bộ ứng dụng.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: (theme.textTheme.bodyLarge?.fontSize ?? 16) * fontSizeScale,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Kéo thanh trượt bên dưới để điều chỉnh kích thước văn bản phù hợp với mắt của bạn.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          
          // Slider Control Area
          Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, -4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.format_size, size: 16, color: theme.colorScheme.onSurfaceVariant),
                Expanded(
                  child: Slider(
                    value: fontSizeScale,
                    min: 0.8,
                    max: 1.4,
                    divisions: 4,
                    activeColor: theme.colorScheme.primary,
                    onChanged: (value) {
                      ref.read(fontSizeControllerProvider.notifier).setScale(value);
                    },
                  ),
                ),
                Icon(Icons.format_size, size: 28, color: theme.colorScheme.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
