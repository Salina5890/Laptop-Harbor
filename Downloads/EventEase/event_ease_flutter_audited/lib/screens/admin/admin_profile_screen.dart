import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/user_avatar.dart';


class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  int _totalUsers = 0;
  int _totalEvents = 0;
  int _pendingCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final users = await DataService.instance.getAllUsers();
    final events = await DataService.instance.getAllEvents();
    final pendingEvents = await DataService.instance.getPendingEvents();
    final pendingOrganizers = users.where((u) => u.isPendingOrganizer).length;
    if (!mounted) return;
    setState(() {
      _totalUsers = users.length;
      _totalEvents = events.length;
      _pendingCount = pendingEvents.length + pendingOrganizers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();
    final user = auth.currentUser.value;
    if (user == null) return const SizedBox.shrink();

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.forestDark, AppColors.forest],
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  UserAvatar(url: user.avatarUrl, size: 68, background: AppColors.forestLight, iconColor: AppColors.stone300),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.purple600, border: Border.all(color: AppColors.forest, width: 2.5)), alignment: Alignment.center, child: const Icon(LucideIcons.shieldCheck, size: 12, color: Colors.white)),
                  ),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(child: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 17, weight: FontWeight.w700, color: AppColors.cream))),
                      ]),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.purple600.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(999), border: Border.all(color: AppColors.purple600.withValues(alpha: 0.5))),
                        child: Text('ADMINISTRATOR', style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.purple200, letterSpacing: 0.5)),
                      ),
                      const SizedBox(height: 6),
                      Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: AppColors.stone300)),
                      if (user.phone != null && user.phone!.isNotEmpty) Text(user.phone!, style: AppText.body(size: 10.5, color: AppColors.stone400)),
                    ],
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: _snapshot(LucideIcons.users, _loading ? '—' : '$_totalUsers', 'Members')),
                    const SizedBox(width: 10),
                    Expanded(child: _snapshot(LucideIcons.calendarCheck, _loading ? '—' : '$_totalEvents', 'Events')),
                    const SizedBox(width: 10),
                    Expanded(child: _snapshot(LucideIcons.checkSquare, _loading ? '—' : '$_pendingCount', 'Pending')),
                  ]),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(24)),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [const Icon(LucideIcons.checkSquare, size: 14, color: AppColors.amber400), const SizedBox(width: 6), Flexible(child: Text('Review Pending Approvals', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.cream)))]),
                          const SizedBox(height: 3),
                          Text('Event submissions and organizer role requests.', style: AppText.body(size: 10.5, color: AppColors.stone300)),
                        ]),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () => nav.setActiveTab('approvals'),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppColors.emerald500, borderRadius: BorderRadius.circular(12)), child: Text('Open', style: AppText.body(size: 11, weight: FontWeight.w800, color: AppColors.stone950))),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _sectionCard('Administration', [
                    _row(LucideIcons.checkSquare, 'Approvals Queue', 'Approve or reject events and hosts', () => nav.setActiveTab('approvals')),
                    _row(LucideIcons.users, 'Manage Users', 'View, filter, and moderate every account', () => nav.setActiveTab('users')),
                    _row(LucideIcons.calendarCheck, 'Manage Events', 'Browse and moderate all platform events', () => nav.setActiveTab('events')),
                  ]),
                  const SizedBox(height: 14),
                  _sectionCard('Account & Security', [
                    _row(LucideIcons.user, 'Personal Information', 'Name, email, and contact details', () => nav.navigate(AppScreen.editProfile)),
                    _row(LucideIcons.keyRound, 'Password & Security', 'Update your access credentials', () => nav.navigate(AppScreen.changePassword)),
                    _row(LucideIcons.bell, 'Notifications & Alerts', 'Push, email, and event reminder alerts', () => nav.navigate(AppScreen.notificationPreferences)),
                  ]),
                  const SizedBox(height: 14),
                  _sectionCard('Support & Platform', [
                    _row(LucideIcons.info, 'About EventEase', 'Platform mission and version info', () => nav.navigate(AppScreen.about)),
                    _row(LucideIcons.mail, 'Contact Support', 'Send an inquiry directly to administration', () => nav.navigate(AppScreen.contactUs)),
                  ]),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => ConfirmDialog.show(
                      context,
                      variant: ConfirmVariant.danger,
                      title: 'Sign Out?',
                      description: 'Are you sure you want to end your current Administrator session?',
                      confirmText: 'Sign Out',
                      cancelText: 'Cancel',
                      onConfirm: () async => auth.logout(),
                    ),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                        const Icon(LucideIcons.logOut, size: 15, color: AppColors.rose700),
                        const SizedBox(width: 8),
                        Text('Sign Out of EventEase', style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.rose700)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _snapshot(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: AppColors.forest),
        const SizedBox(height: 6),
        Text(value, style: AppText.display(size: 16, weight: FontWeight.w700, color: AppColors.stone900)),
        const SizedBox(height: 2),
        Text(label, style: AppText.body(size: 9.5, weight: FontWeight.w600, color: AppColors.stone500)),
      ]),
    );
  }

  Widget _sectionCard(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), child: Text(title.toUpperCase(), style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5))),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.stone100, borderRadius: BorderRadius.circular(11)), alignment: Alignment.center, child: Icon(icon, size: 15, color: AppColors.forest)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                Text(subtitle, style: AppText.body(size: 10.5, color: AppColors.stone500)),
              ]),
            ),
            const Icon(LucideIcons.chevronRight, size: 15, color: AppColors.stone400),
          ],
        ),
      ),
    );
  }
}
