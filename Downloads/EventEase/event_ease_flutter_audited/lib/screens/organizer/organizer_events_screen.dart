import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/success_alert.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_field.dart';
import '../../widgets/status_badge.dart';

const _kFilterTabs = [
  ('all', 'All'),
  ('approved', 'Published'),
  ('pending', 'Pending'),
  ('rejected', 'Rejected'),
  ('completed', 'Completed'),
  ('cancelled', 'Cancelled'),
];

class OrganizerEventsScreen extends StatefulWidget {
  const OrganizerEventsScreen({super.key});

  @override
  State<OrganizerEventsScreen> createState() => _OrganizerEventsScreenState();
}

class _OrganizerEventsScreenState extends State<OrganizerEventsScreen> {
  List<EventItem> _events = [];
  String _filterTab = 'all';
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
    final list = await DataService.instance.getEventsByOrganizer(user.id);
    if (!mounted) return;
    setState(() {
      _events = list;
      _loading = false;
    });
  }

  List<EventItem> get _filtered => _filterTab == 'all' ? _events : _events.where((e) => e.status.label == _filterTab).toList();

  void _showCancelModal(EventItem evt) {
    final reasonCtrl = TextEditingController();
    bool submitting = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheetState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.rose50, borderRadius: BorderRadius.circular(16)), alignment: Alignment.center, child: const Icon(LucideIcons.triangleAlert, size: 18, color: AppColors.rose700)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Cancel Event', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                      Text(evt.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                AppFormField(
                  label: 'Reason for Cancellation',
                  helper: 'Registered attendees will receive this explanation.',
                  required: true,
                  child: AppTextarea(controller: reasonCtrl, minLines: 3, placeholder: 'e.g., Unforeseen weather hazard / venue maintenance...', enabled: !submitting),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: AppButton.secondary(label: 'Back', onPressed: submitting ? null : () => Navigator.of(ctx).maybePop())),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton.danger(
                      label: 'Confirm Cancel',
                      loading: submitting,
                      onPressed: () async {
                        if (reasonCtrl.text.trim().isEmpty) {
                          Get.find<ToastController>().error('Reason Required', 'Please explain the reason for cancelling this event.');
                          return;
                        }
                        setSheetState(() => submitting = true);
                        try {
                          if (ctx.mounted) {
                            showSuccessAlert(ctx, 'Event cancelled');
                            Navigator.of(ctx).maybePop();
                          }
                          await _load();
                        } catch (err) {
                          Get.find<ToastController>().error('Error', err.toString().replaceFirst('Exception: ', ''));
                        } finally {
                          setSheetState(() => submitting = false);
                        }
                      },
                    ),
                  ),
                ]),
              ],
            ),
          ),
        );
      }),
    );
  }

  Future<void> _showDeleteConfirm(EventItem evt) async {
    await ConfirmDialog.show(
      context,
      variant: ConfirmVariant.danger,
      title: 'Delete Event?',
      description: 'Are you sure you want to permanently delete "${evt.title}"?',
      confirmText: 'Delete',
      onConfirm: () async {
        try {
          await DataService.instance.deleteEvent(evt.id);
          Get.find<ToastController>().success('Event Removed', '"${evt.title}" was deleted.');
          await _load();
        } catch (err) {
          Get.find<ToastController>().error('Delete Failed', err.toString().replaceFirst('Exception: ', ''));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final filtered = _filtered;

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [const Icon(LucideIcons.calendarDays, size: 18, color: AppColors.forest), const SizedBox(width: 8), Text('Hosted Events', style: AppText.display(size: 15, weight: FontWeight.w700, color: AppColors.stone900))]),
                  InkWell(
                    onTap: () => nav.navigate(AppScreen.createEvent),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(14)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.plus, size: 14, color: Colors.white), const SizedBox(width: 5), Text('New Event', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: Colors.white))])),
                  ),
                ]),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _kFilterTabs.length,
                    separatorBuilder: (ctx, i) => const SizedBox(width: 6),
                    itemBuilder: (ctx, i) {
                      final (id, label) = _kFilterTabs[i];
                      final selected = _filterTab == id;
                      final count = id == 'all' ? _events.length : _events.where((e) => e.status.label == id).length;
                      return InkWell(
                        onTap: () => setState(() => _filterTab = id),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(color: selected ? AppColors.forest : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? AppColors.forest : AppColors.stone200)),
                          alignment: Alignment.center,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(label, style: AppText.body(size: 11, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone700)),
                            const SizedBox(width: 5),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: selected ? AppColors.emerald800 : AppColors.stone200, borderRadius: BorderRadius.circular(999)), child: Text('$count', style: AppText.body(size: 9, weight: FontWeight.w800, color: selected ? AppColors.emerald100 : AppColors.stone700))),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
              child: _loading
                  ? const SizedBox.shrink()
                  : filtered.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                          child: Column(children: [
                            const Icon(LucideIcons.calendarDays, size: 36, color: AppColors.stone400),
                            const SizedBox(height: 8),
                            Text('No events found', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone800)),
                            const SizedBox(height: 4),
                            Text(_filterTab == 'all' ? 'You have not created any events yet.' : 'No events in status "$_filterTab".', textAlign: TextAlign.center, style: AppText.body(size: 11.5, color: AppColors.stone500)),
                            const SizedBox(height: 16),
                            AppButton.primary(label: 'Create New Event', onPressed: () => nav.navigate(AppScreen.createEvent)),
                          ]),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < filtered.length; i++)
                              Padding(padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 14), child: _eventCard(filtered[i]).animate(delay: (i * 40).ms).fadeIn(duration: 300.ms)),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(EventItem evt) {
    final nav = Get.find<NavigationController>();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(evt.imageUrl, width: 76, height: 76, fit: BoxFit.cover)),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)), child: Text(evt.category.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800))),
                  StatusBadge(status: evt.status.label),
                ]),
                const SizedBox(height: 5),
                Text(evt.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 13, weight: FontWeight.w700, color: AppColors.stone900)),
                const SizedBox(height: 3),
                Text('${evt.date} · ${evt.time}', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                const SizedBox(height: 6),
                Row(children: [const Icon(LucideIcons.users, size: 13, color: AppColors.forest), const SizedBox(width: 4), Text('${evt.registeredCount}/${evt.capacity}', style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.stone700))]),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.stone100),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _actionChip(LucideIcons.edit, 'Edit', AppColors.stone100, AppColors.stone700, () => nav.navigate(AppScreen.editEvent, {'eventId': evt.id})),
              _actionChip(LucideIcons.qrCode, 'Scan', AppColors.emerald50, AppColors.emerald900, () => nav.navigate(AppScreen.attendanceScanner, {'eventId': evt.id})),
              _actionChip(LucideIcons.star, 'Feedback', AppColors.amber50, AppColors.amber900, () => nav.navigate(AppScreen.organizerFeedback, {'eventId': evt.id})),
              if (evt.status == EventStatus.approved) InkWell(onTap: () => _showCancelModal(evt), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6), child: Text('Cancel Event', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.rose700)))),
              if (evt.status == EventStatus.cancelled) InkWell(onTap: () => _showDeleteConfirm(evt), child: Container(padding: const EdgeInsets.all(7), child: const Icon(LucideIcons.trash2, size: 15, color: AppColors.stone400))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionChip(IconData icon, String label, Color bg, Color fg, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13, color: fg), const SizedBox(width: 5), Text(label, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: fg))]),
      ),
    );
  }
}
