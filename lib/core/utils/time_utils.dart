class TimeUtils {
  static String formatRelativeTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Gần đây';

    try {
      // NewsData.io thường trả về định dạng "2024-05-20 07:00:00"
      // Cần chuẩn hóa để DateTime.parse hiểu được (thay khoảng trắng bằng T)
      String normalizedDate = dateStr;
      if (dateStr.contains(' ') && !dateStr.contains('T')) {
        normalizedDate = dateStr.replaceFirst(' ', 'T');
      }
      
      final DateTime publishedDate = DateTime.parse(normalizedDate).toLocal();
      final DateTime now = DateTime.now();
      final Duration difference = now.difference(publishedDate);

      if (difference.inSeconds < 60) {
        return 'Vừa xong';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} phút trước';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} giờ trước';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} ngày trước';
      } else {
        return '${publishedDate.day}/${publishedDate.month}/${publishedDate.year}';
      }
    } catch (e) {
      return 'Gần đây';
    }
  }
}
