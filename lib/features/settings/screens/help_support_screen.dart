import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Trợ giúp & Hỗ trợ', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _buildSectionHeader(theme, 'Câu hỏi thường gặp'),
          const SizedBox(height: 16),
          _buildFAQItem(
            theme,
            'Làm cách nào để lưu bài viết?',
            'Bạn có thể lưu bài viết bằng cách nhấn vào biểu tượng Bookmark (hình dải băng) khi đang xem chi tiết bài viết.',
          ),
          _buildFAQItem(
            theme,
            'Tôi có thể đọc tin tức khi không có mạng không?',
            'Có, những bài viết bạn đã lưu sẽ được tải về máy và bạn có thể đọc chúng bất cứ lúc nào trong mục "Đã lưu", ngay cả khi không có kết nối internet.',
          ),
          _buildFAQItem(
            theme,
            'Làm sao để đổi ảnh đại diện?',
            'Bạn vào mục Cài đặt -> Tài khoản. Tại đây bạn có thể nhấn vào biểu tượng máy ảnh trên ảnh đại diện để chọn ảnh mới từ thư viện hoặc chụp ảnh mới.',
          ),
          _buildFAQItem(
            theme,
            'Quên mật khẩu thì phải làm sao?',
            'Tại màn hình đăng nhập, bạn nhấn vào dòng "Quên mật khẩu?". Hệ thống sẽ yêu cầu bạn nhập email để xác thực và cho phép bạn đặt lại mật khẩu mới.',
          ),
          
          const SizedBox(height: 32),
          _buildSectionHeader(theme, 'Liên hệ hỗ trợ'),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: theme.colorScheme.primary.withValues(alpha: 0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildContactItem(
                    theme,
                    icon: Icons.email_outlined,
                    title: 'Email hỗ trợ',
                    subtitle: 'support@newsdtt.com',
                  ),
                  const Divider(height: 32),
                  _buildContactItem(
                    theme,
                    icon: Icons.phone_outlined,
                    title: 'Hotline',
                    subtitle: '1900 123 456',
                  ),
                  const Divider(height: 32),
                  _buildContactItem(
                    theme,
                    icon: Icons.language_outlined,
                    title: 'Website',
                    subtitle: 'www.newsdtt.com',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
          const Center(
            child: Text(
              'Phiên bản 1.0.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildFAQItem(ThemeData theme, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(ThemeData theme, {required IconData icon, required String title, required String subtitle}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(subtitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}
