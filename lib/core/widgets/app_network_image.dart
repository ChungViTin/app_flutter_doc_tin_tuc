import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Xử lý trường hợp URL trống
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildFallbackImage();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!,
      width: width,
      height: height,
      fit: fit,
      // 2. Hiệu ứng Shimmer trong lúc tải cho chuyên nghiệp
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: width,
          height: height,
          color: Colors.white,
        ),
      ),
      // 3. Xử lý khi tải lỗi (Handshake, 404, etc.)
      errorWidget: (context, url, error) => _buildFallbackImage(),
    );
  }

  Widget _buildFallbackImage() {
    return Image.asset(
      'assets/images/temp_image.jpg',
      width: width,
      height: height,
      fit: fit,
      // Đề phòng trường hợp file assets cũng chưa có, hiện icon default
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: const Icon(Icons.image, color: Colors.grey),
      ),
    );
  }
}
