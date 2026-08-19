import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';


class UserAvatar extends StatelessWidget {
  final String? url;
  final double size;
  final Color? background;
  final Color? iconColor;
  final Border? border;

  const UserAvatar({super.key, required this.url, this.size = 40, this.background, this.iconColor, this.border});

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.trim().isNotEmpty;
    final fallback = Icon(LucideIcons.userRound, size: size * 0.56, color: iconColor ?? AppColors.stone400);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: background ?? AppColors.stone100, border: border),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasUrl
          ? Image.network(
              url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => fallback,
            )
          : fallback,
    );
  }
}
