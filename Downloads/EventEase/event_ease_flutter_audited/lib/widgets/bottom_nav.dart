import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../data/models/models.dart';
import '../services/data_service.dart';
import '../state/auth_controller.dart';
import '../state/navigation_controller.dart';

class _TabItem {
  final String id;
  final String label;
  final IconData icon;
  final bool isFab;
  const _TabItem(this.id, this.label, this.icon, {this.isFab = false});
}

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int _pendingApprovals = 0;

  @override
  void initState() {
    super.initState();
    _loadPending();
  }

  Future<void> _loadPending() async {
    final auth = Get.find<AuthController>();
    if (auth.currentUser.value?.role == UserRole.admin) {
      final items = await DataService.instance.getPendingEvents();
      if (mounted) setState(() => _pendingApprovals = items.length);
    }
  }

  static const _attendeeTabs = [
    _TabItem('home', 'Home', LucideIcons.home),
    _TabItem('discover', 'Discover', LucideIcons.compass),
    _TabItem('my-events', 'My Events', LucideIcons.ticket),
    _TabItem('favorites', 'Favorites', LucideIcons.heart),
    _TabItem('profile', 'Profile', LucideIcons.user),
  ];

  static const _organizerTabs = [
    _TabItem('dashboard', 'Dashboard', LucideIcons.layoutDashboard),
    _TabItem('my-events', 'My Events', LucideIcons.calendarDays),
    _TabItem('create-event', 'Create', LucideIcons.plus, isFab: true),
    _TabItem('participants', 'Attendees', LucideIcons.users),
    _TabItem('profile', 'Profile', LucideIcons.user),
  ];

  static const _adminTabs = [
    _TabItem('dashboard', 'Overview', LucideIcons.layoutDashboard),
    _TabItem('approvals', 'Approvals', LucideIcons.checkSquare),
    _TabItem('users', 'Users', LucideIcons.users),
    _TabItem('events', 'Events', LucideIcons.calendarCheck),
    _TabItem('profile', 'Profile', LucideIcons.user),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();

    return Obx(() {
      final user = auth.currentUser.value;
      if (user == null) return const SizedBox.shrink();

      final tabs = user.role == UserRole.admin
          ? _adminTabs
          : (user.role == UserRole.organizer ? _organizerTabs : _attendeeTabs);

      return Container(
        decoration: BoxDecoration(
          color: AppColors.creamCard.withValues(alpha: 0.97),
          border: const Border(top: BorderSide(color: AppColors.stone200)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final tab in tabs)
                  tab.isFab ? _fabTab(tab, nav) : _regularTab(tab, nav, user),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _fabTab(_TabItem tab, NavigationController nav) {
    final isActive = nav.activeTab.value == tab.id;
    return InkWell(
      onTap: () => nav.setActiveTab(tab.id),
      child: Padding(
        padding: const EdgeInsets.only(top: 0),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Transform.translate(
            offset: const Offset(0, -12),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.forest,
                boxShadow: [BoxShadow(color: AppColors.forest.withValues(alpha: isActive ? 0.35 : 0.2), blurRadius: 14, offset: const Offset(0, 4))],
              ),
              alignment: Alignment.center,
              child: const Icon(LucideIcons.plus, size: 24, color: Colors.white),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -8),
            child: Text(tab.label, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.stone700)),
          ),
        ]),
      ),
    );
  }

  Widget _regularTab(_TabItem tab, NavigationController nav, AppUser user) {
    final isActive = nav.activeTab.value == tab.id;
    final badge = tab.id == 'approvals' ? _pendingApprovals : 0;

    return Expanded(
      child: InkWell(
        onTap: () => nav.setActiveTab(tab.id),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(tab.icon, size: isActive ? 21 : 19, color: isActive ? AppColors.forest : AppColors.stone400),
              if (badge > 0)
                Positioned(
                  top: -4,
                  right: -8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(color: AppColors.rose500, borderRadius: BorderRadius.circular(999)),
                    child: Text('$badge', style: AppText.body(size: 8.5, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
            ]),
            const SizedBox(height: 3),
            Text(tab.label, style: AppText.body(size: 9.5, weight: isActive ? FontWeight.w800 : FontWeight.w500, color: isActive ? AppColors.forest : AppColors.stone500)),
            const SizedBox(height: 2),
            Container(width: isActive ? 20 : 0, height: 2.5, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(999))),
          ],
        ),
      ),
    );
  }
}
