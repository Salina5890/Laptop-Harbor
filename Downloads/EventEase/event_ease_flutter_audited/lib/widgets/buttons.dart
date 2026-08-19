import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, danger, ghost, cream }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final IconData? icon;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.loading = false,
    this.icon,
    this.fullWidth = false,
  });

  const AppButton.primary({super.key, required this.label, this.onPressed, this.size = AppButtonSize.md, this.loading = false, this.icon, this.fullWidth = false})
      : variant = AppButtonVariant.primary;
  const AppButton.secondary({super.key, required this.label, this.onPressed, this.size = AppButtonSize.md, this.loading = false, this.icon, this.fullWidth = false})
      : variant = AppButtonVariant.secondary;
  const AppButton.danger({super.key, required this.label, this.onPressed, this.size = AppButtonSize.md, this.loading = false, this.icon, this.fullWidth = false})
      : variant = AppButtonVariant.danger;
  const AppButton.ghost({super.key, required this.label, this.onPressed, this.size = AppButtonSize.md, this.loading = false, this.icon, this.fullWidth = false})
      : variant = AppButtonVariant.ghost;

  double get _height => switch (size) {
        AppButtonSize.sm => 38,
        AppButtonSize.md => 44,
        AppButtonSize.lg => 50,
      };

  double get _fontSize => switch (size) {
        AppButtonSize.sm => 12,
        AppButtonSize.md => 13,
        AppButtonSize.lg => 14.5,
      };

  double get _radius => size == AppButtonSize.lg ? 18 : 14;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    final Color bg;
    final Color fg;
    final Color border;
    switch (variant) {
      case AppButtonVariant.primary:
        bg = AppColors.forest;
        fg = AppColors.cream;
        border = AppColors.forestLight;
        break;
      case AppButtonVariant.secondary:
        bg = Colors.white;
        fg = AppColors.stone800;
        border = AppColors.stone300;
        break;
      case AppButtonVariant.danger:
        bg = AppColors.terracotta;
        fg = Colors.white;
        border = const Color(0xFFEA580C);
        break;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = AppColors.stone700;
        border = Colors.transparent;
        break;
      case AppButtonVariant.cream:
        bg = AppColors.cream;
        fg = AppColors.forest;
        border = const Color(0xFFE2DCCE);
        break;
    }

    final content = loading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(size: _fontSize, weight: FontWeight.w700, color: fg),
                ),
              ),
            ],
          );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: _height,
      child: Material(
        color: disabled && variant != AppButtonVariant.ghost ? bg.withValues(alpha: 0.5) : bg,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(_radius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(color: border),
            ),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );
  }
}
