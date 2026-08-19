import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../state/toast_controller.dart';

class ToastOverlay extends StatelessWidget {
  const ToastOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final toast = Get.find<ToastController>();
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(() {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final t in toast.toasts)
                      Padding(
                        key: ValueKey(t.id),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ToastCard(toast: t),
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  final ToastMessage toast;
  const _ToastCard({required this.toast});

  @override
  Widget build(BuildContext context) {
    final isSuccess = toast.type == ToastType.success;
    final isError = toast.type == ToastType.error;

    final bg = isSuccess ? AppColors.forest : (isError ? const Color(0xFF451212) : AppColors.stone900);
    final icon = isSuccess ? LucideIcons.checkCircle2 : (isError ? LucideIcons.alertCircle : LucideIcons.info);
    final iconColor = isSuccess ? AppColors.emerald400 : (isError ? AppColors.rose400 : AppColors.amber400);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 19, color: iconColor)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(toast.title, style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.stone100)),
                  if (toast.message != null) ...[
                    const SizedBox(height: 2),
                    Text(toast.message!, style: AppText.body(size: 11.5, color: AppColors.stone300, height: 1.35)),
                  ],
                ],
              ),
            ),
            InkWell(
              onTap: () => Get.find<ToastController>().removeToast(toast.id),
              borderRadius: BorderRadius.circular(8),
              child: const Padding(padding: EdgeInsets.all(2), child: Icon(LucideIcons.x, size: 15, color: AppColors.stone400)),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: -0.08, end: 0, duration: 220.ms, curve: Curves.easeOut);
  }
}
