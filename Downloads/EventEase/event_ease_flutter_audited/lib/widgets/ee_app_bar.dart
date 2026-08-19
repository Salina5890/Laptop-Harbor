import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../data/mock/mock_data.dart';
import '../data/models/models.dart';
import '../state/auth_controller.dart';
import '../state/navigation_controller.dart';
import 'logo_mark.dart';
import 'user_avatar.dart';

enum EEAppBarVariant { forest, light }

class EEAppBar extends StatefulWidget {
  final String? title;
  final String? subtitle;
  final EEAppBarVariant variant;
  final bool showBack;
  final bool showNotifications;
  final bool showRoleBadge;

  const EEAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.variant = EEAppBarVariant.light,
    this.showBack = false,
    this.showNotifications = true,
    this.showRoleBadge = true,
  });

  @override
  State<EEAppBar> createState() => _EEAppBarState();
}

class _EEAppBarState extends State<EEAppBar> {
  final _linkKey = GlobalKey();
  OverlayEntry? _overlay;

  @override
  void dispose() {
    _overlay?.remove();
    super.dispose();
  }

  void _toggleSwitcher(AuthController auth) {
    if (_overlay != null) {
      _overlay!.remove();
      _overlay = null;
      return;
    }
    final box = _linkKey.currentContext!.findRenderObject() as RenderBox;
    final offset = box.localToGlobal(Offset.zero);

    _overlay = OverlayEntry(builder: (ctx) {
      return Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () {
              _overlay?.remove();
              _overlay = null;
            },
            behavior: HitTestBehavior.translucent,
          ),
        ),
        Positioned(
          top: offset.dy + box.size.height + 6,
          right: 16,
          width: 230,
          child: Material(
            color: Colors.white,
            elevation: 8,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                    child: Text('SWITCH DEMO USER', style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5)),
                  ),
                  for (final u in MockData.initialUsers().take(7))
                    _switchRow(u, auth),
                ],
              ),
            ),
          ),
        ),
      ]);
    });
    Overlay.of(context, rootOverlay: true).insert(_overlay!);
  }

  Widget _switchRow(AppUser u, AuthController auth) {
    final selected = auth.currentUser.value?.id == u.id;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        auth.quickSwitch(u.id);
        _overlay?.remove();
        _overlay = null;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: selected ? AppColors.emerald50 : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          UserAvatar(url: u.avatarUrl, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: selected ? AppColors.forest : AppColors.stone700)),
                Text('${u.role.label}${u.isPendingOrganizer ? ' (Pending Org)' : ''}', style: AppText.body(size: 9.5, color: AppColors.stone500)),
              ],
            ),
          ),
          if (selected) const Icon(LucideIcons.check, size: 14, color: AppColors.emerald700),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();
    final isForest = widget.variant == EEAppBarVariant.forest;

    return Obx(() {
      final user = auth.currentUser.value;
      return Container(
        height: 56,
        decoration: BoxDecoration(
          color: isForest ? AppColors.forest : AppColors.creamCard.withValues(alpha: 0.97),
          border: Border(bottom: BorderSide(color: isForest ? AppColors.forestLight : AppColors.stone200.withValues(alpha: 0.8))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Row(children: [
                if (widget.showBack && nav.canGoBack)
                  InkWell(
                    onTap: nav.goBack,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(LucideIcons.arrowLeft, size: 20, color: isForest ? Colors.white : AppColors.stone800),
                    ),
                  )
                else
                  GestureDetector(
                    key: _linkKey,
                    onTap: () => _toggleSwitcher(auth),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      LogoMark(size: LogoSize.sm, variant: isForest ? LogoVariant.creamOnGreen : LogoVariant.greenOnCream),
                      const SizedBox(width: 8),
                      Text('EventEase', style: AppText.display(size: 16, weight: FontWeight.w700, color: isForest ? AppColors.cream : AppColors.forest)),
                    ]),
                  ),
                if (widget.title != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 13, weight: FontWeight.w700, color: isForest ? Colors.white : AppColors.stone900)),
                        if (widget.subtitle != null)
                          Text(widget.subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: isForest ? AppColors.emerald200 : AppColors.stone500)),
                      ],
                    ),
                  ),
                ],
              ]),
            ),

            if (widget.showNotifications && user != null)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => nav.navigate(AppScreen.notifications),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Icon(LucideIcons.bell, size: 19, color: isForest ? Colors.white : AppColors.stone700),
                    if (auth.unreadCount.value > 0)
                      Positioned(
                        top: -1,
                        right: -1,
                        child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.amber500)),
                      ),
                  ]),
                ),
              ),
          ],
        ),
      );
    });
  }
}
