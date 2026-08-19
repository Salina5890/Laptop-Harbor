import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

enum StatCardVariant { defaultVariant, forest, amber }

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtext;
  final IconData icon;
  final Color? iconColor;
  final String? trend;
  final StatCardVariant variant;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.subtext,
    required this.icon,
    this.iconColor,
    this.trend,
    this.variant = StatCardVariant.defaultVariant,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isForest = variant == StatCardVariant.forest;
    final isAmber = variant == StatCardVariant.amber;

    final bg = isForest ? AppColors.forest : (isAmber ? AppColors.amber50 : Colors.white);
    final fg = isForest ? Colors.white : (isAmber ? const Color(0xFF451A03) : AppColors.stone900);
    final labelColor = isForest ? AppColors.emerald300 : (isAmber ? AppColors.amber800 : AppColors.stone500);
    final iconBg = isForest ? AppColors.emerald900.withValues(alpha: 0.6) : (isAmber ? const Color(0xFFFDE68A).withValues(alpha: 0.6) : AppColors.stone100);
    final iconFg = iconColor ?? (isForest ? AppColors.emerald300 : (isAmber ? AppColors.amber800 : AppColors.forest));
    final subColor = isForest ? AppColors.stone300 : (isAmber ? AppColors.amber800.withValues(alpha: 0.8) : AppColors.stone500);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isForest ? AppColors.forestLight : AppColors.stone200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      label.toUpperCase(),
                      style: AppText.body(size: 10.5, weight: FontWeight.w700, color: labelColor, letterSpacing: 0.4),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 17, color: iconFg),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: AppText.display(size: 21, weight: FontWeight.w700, color: fg)),
                  if (trend != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: isForest ? AppColors.emerald800.withValues(alpha: 0.8) : AppColors.emerald50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(trend!, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: isForest ? AppColors.emerald200 : AppColors.emerald700)),
                    ),
                  ],
                ],
              ),
              if (subtext != null) ...[
                const SizedBox(height: 3),
                Text(subtext!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: subColor)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
