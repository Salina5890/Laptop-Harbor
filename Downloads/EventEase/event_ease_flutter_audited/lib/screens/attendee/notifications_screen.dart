import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    setState(() => _loading = true);
    final list = await DataService.instance.getNotificationsByUser(user.id);
    if (!mounted) return;
    setState(() {
      _notifications = list;
      _loading = false;
    });
  }

  Future<void> _markAllRead() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await DataService.instance.markAllNotificationsAsRead(user.id);
    await _load();
    await Get.find<AuthController>().refreshNotifications();
    Get.find<ToastController>().success('Notifications Updated', 'Marked all as read.');
  }

  Future<void> _onTapNotif(AppNotification notif) async {
    if (!notif.isRead) {
      await DataService.instance.markNotificationAsRead(notif.id);
      await _load();
      await Get.find<AuthController>().refreshNotifications();
    }
    if (notif.eventId != null) {
      Get.find<NavigationController>().navigate(AppScreen.eventDetails, {'eventId': notif.eventId!});
    }
  }

  IconData _iconFor(NotificationType t) => switch (t) {
        NotificationType.confirmation => LucideIcons.ticket,
        NotificationType.reminder => LucideIcons.calendar,
        NotificationType.change => LucideIcons.triangleAlert,
        NotificationType.cancellation => LucideIcons.triangleAlert,
        NotificationType.feedbackRequest => LucideIcons.messageSquare,
        NotificationType.announcement => LucideIcons.megaphone,
      };

  Color _iconColor(NotificationType t) => switch (t) {
        NotificationType.confirmation => AppColors.emerald600,
        NotificationType.reminder => AppColors.sky600,
        NotificationType.change => AppColors.amber600,
        NotificationType.cancellation => AppColors.rose600,
        NotificationType.feedbackRequest => AppColors.indigo600,
        NotificationType.announcement => AppColors.forest,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [const Icon(LucideIcons.bell, size: 18, color: AppColors.forest), const SizedBox(width: 8), Text('Activity & Updates', style: AppText.display(size: 15, weight: FontWeight.w700, color: AppColors.stone900))]),
                Row(children: [
                  InkWell(onTap: _markAllRead, child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.checkCheck, size: 13, color: AppColors.forest), const SizedBox(width: 4), Text('Mark all read', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.forest))])),
                  const SizedBox(width: 12),
                  InkWell(onTap: () => Get.find<NavigationController>().navigate(AppScreen.notificationPreferences), child: const Icon(LucideIcons.settings, size: 16, color: AppColors.stone500)),
                ]),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
              child: _loading
                  ? Column(children: [Container(height: 78, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)))])
                  : _notifications.isEmpty
                      ? const EmptyState(icon: LucideIcons.bell, title: 'All caught up', description: 'You have no notifications or reminders at this time.')
                      : Column(
                          children: [
                            for (int i = 0; i < _notifications.length; i++)
                              Padding(
                                padding: EdgeInsets.only(bottom: i == _notifications.length - 1 ? 0 : 10),
                                child: _notifCard(_notifications[i]).animate(delay: (i * 30).ms).fadeIn(duration: 250.ms),
                              ),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notifCard(AppNotification notif) {
    String dateStr = '';
    try {
      dateStr = DateFormat('MMM d').format(DateTime.parse(notif.createdAt));
    } catch (_) {}

    return InkWell(
      onTap: () => _onTapNotif(notif),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.white : AppColors.emerald50.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: notif.isRead ? AppColors.stone200.withValues(alpha: 0.8) : const Color(0xFF6EE7B7)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: notif.isRead ? AppColors.stone100 : Colors.white, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: Icon(_iconFor(notif.type), size: 16, color: _iconColor(notif.type))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(notif.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w800, color: notif.isRead ? AppColors.stone800 : AppColors.forest))),
                    const SizedBox(width: 6),
                    Text(dateStr, style: AppText.body(size: 9.5, color: AppColors.stone400)),
                  ]),
                  const SizedBox(height: 3),
                  Text(notif.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11, color: AppColors.stone600, height: 1.4)),
                ],
              ),
            ),
            if (!notif.isRead) ...[
              const SizedBox(width: 8),
              Padding(padding: const EdgeInsets.only(top: 5), child: Container(width: 7, height: 7, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald600))),
            ],
          ],
        ),
      ),
    );
  }
}
