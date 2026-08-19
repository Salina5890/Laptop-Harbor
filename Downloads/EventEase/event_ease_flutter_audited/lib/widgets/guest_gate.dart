import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../state/auth_controller.dart';
import '../state/navigation_controller.dart';
import 'buttons.dart';


class GuestGate {
  GuestGate._();

  static bool block(BuildContext context, {String action = 'continue'}) {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null || !user.isGuest) return false;
    _showSheet(context, action);
    return true;
  }

  static void _showSheet(BuildContext context, String action) {
    final nav = Get.find<NavigationController>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(22, 22, 22, 28 + MediaQuery.of(ctx).padding.bottom),
        decoration: const BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 18), decoration: BoxDecoration(color: AppColors.stone300, borderRadius: BorderRadius.circular(999))),
            ),
            Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(16)), alignment: Alignment.center, child: const Icon(LucideIcons.userPlus, size: 22, color: AppColors.amber300)),
            const SizedBox(height: 14),
            Text('Create a Free Account', style: AppText.display(size: 17, weight: FontWeight.w700, color: AppColors.stone900)),
            const SizedBox(height: 6),
            Text("You're browsing as a Guest. Sign up to $action — it only takes a minute.", style: AppText.body(size: 12.5, color: AppColors.stone600, height: 1.45)),
            const SizedBox(height: 20),
            AppButton.primary(
              label: 'Create Account',
              icon: LucideIcons.arrowRight,
              fullWidth: true,
              onPressed: () {
                Navigator.of(ctx).maybePop();
                nav.resetToAuth(AppScreen.register);
                Get.find<AuthController>().endGuestSession();
              },
            ),
            const SizedBox(height: 8),
            AppButton.secondary(
              label: 'I already have an account',
              fullWidth: true,
              onPressed: () {
                Navigator.of(ctx).maybePop();
                nav.resetToAuth(AppScreen.login);
                Get.find<AuthController>().endGuestSession();
              },
            ),
          ],
        ),
      ),
    );
  }
}
