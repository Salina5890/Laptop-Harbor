import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import 'buttons.dart';

enum ConfirmVariant { danger, primary, warning }

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String description;
  final String confirmText;
  final String cancelText;
  final ConfirmVariant variant;
  final bool loading;
  final VoidCallback onConfirm;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.description,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.variant = ConfirmVariant.primary,
    this.loading = false,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String description,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    ConfirmVariant variant = ConfirmVariant.primary,
    required Future<void> Function() onConfirm,
  }) async {
    bool loading = false;
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim, anim2) {
        return StatefulBuilder(builder: (ctx, setState) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ConfirmDialog(
                title: title,
                description: description,
                confirmText: confirmText,
                cancelText: cancelText,
                variant: variant,
                loading: loading,
                onConfirm: () async {
                  setState(() => loading = true);
                  try {
                    await onConfirm();
                  } finally {
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  }
                },
              ),
            ),
          );
        });
      },
      transitionBuilder: (ctx, anim, anim2, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return Opacity(
          opacity: anim.value.clamp(0, 1),
          child: Transform.scale(scale: 0.94 + 0.06 * curved.value, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDanger = variant == ConfirmVariant.danger;
    final isWarning = variant == ConfirmVariant.warning;
    final iconBg = isDanger ? AppColors.rose50 : (isWarning ? AppColors.amber50 : AppColors.emerald50);
    final iconFg = isDanger ? AppColors.rose700 : (isWarning ? AppColors.amber700 : AppColors.forest);
    final icon = isDanger ? LucideIcons.trash2 : (isWarning ? LucideIcons.alertTriangle : LucideIcons.info);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 22, color: iconFg),
                  ),
                  if (!loading)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(LucideIcons.x, size: 18, color: AppColors.stone400),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(title, style: AppText.display(size: 17, weight: FontWeight.w700, color: AppColors.stone900, height: 1.25)),
              const SizedBox(height: 7),
              Text(description, style: AppText.body(size: 13, color: AppColors.stone600, height: 1.45)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: cancelText,
                      onPressed: loading ? null : () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: isDanger
                        ? AppButton.danger(label: confirmText, onPressed: loading ? null : onConfirm, loading: loading)
                        : AppButton.primary(label: confirmText, onPressed: loading ? null : onConfirm, loading: loading),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
