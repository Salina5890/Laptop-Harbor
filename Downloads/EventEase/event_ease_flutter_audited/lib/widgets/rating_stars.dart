import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

enum RatingSize { sm, md, lg }

class RatingStars extends StatelessWidget {
  final double value;
  final ValueChanged<int>? onChanged;
  final int max;
  final RatingSize size;
  final bool showLabel;

  const RatingStars({
    super.key,
    required this.value,
    this.onChanged,
    this.max = 5,
    this.size = RatingSize.md,
    this.showLabel = false,
  });

  double get _starSize => switch (size) {
        RatingSize.sm => 14,
        RatingSize.md => 20,
        RatingSize.lg => 28,
      };

  @override
  Widget build(BuildContext context) {
    final readOnly = onChanged == null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= max; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: GestureDetector(
              onTap: readOnly ? null : () => onChanged!(i),
              child: Icon(
                LucideIcons.star,
                size: _starSize,
                color: i <= value ? AppColors.amber500 : AppColors.stone300,
                fill: i <= value ? 1.0 : 0.0,
              ),
            ),
          ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            value > 0 ? value.toStringAsFixed(1) : 'Not rated',
            style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone700),
          ),
        ],
      ],
    );
  }
}
