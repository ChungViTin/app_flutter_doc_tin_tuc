import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class UserAvatar extends StatelessWidget {
  final String? avatarPath;
  final double radius;
  final IconData defaultIcon;

  const UserAvatar({
    super.key,
    this.avatarPath,
    this.radius = 24,
    this.defaultIcon = Icons.person,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Trường hợp không có ảnh
    if (avatarPath == null || avatarPath!.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        child: Icon(
          defaultIcon,
          size: radius,
          color: theme.colorScheme.primary,
        ),
      );
    }

    // Kiểm tra xem là link mạng hay đường dẫn file cục bộ
    final isNetwork = avatarPath!.startsWith('http') || avatarPath!.startsWith('https');

    if (isNetwork) {
      return CachedNetworkImage(
        imageUrl: avatarPath!,
        imageBuilder: (context, imageProvider) => CircleAvatar(
          radius: radius,
          backgroundImage: imageProvider,
        ),
        placeholder: (context, url) => CircleAvatar(
          radius: radius,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) => CircleAvatar(
          radius: radius,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          child: Icon(defaultIcon, size: radius, color: theme.colorScheme.primary),
        ),
      );
    } else {
      // Ảnh từ file cục bộ (sau khi chụp/chọn từ gallery)
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(avatarPath!)),
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      );
    }
  }
}
