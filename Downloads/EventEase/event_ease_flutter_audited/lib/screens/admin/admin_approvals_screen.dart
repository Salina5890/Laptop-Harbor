import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/user_avatar.dart';


class AdminApprovalsScreen extends StatefulWidget {
  const AdminApprovalsScreen({super.key});

  @override
  State<AdminApprovalsScreen> createState() => _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState extends State<AdminApprovalsScreen> {
  List<EventItem> _pendingEvents = [];
  List<AppUser> _pendingOrganizers = [];
  bool _loading = true;
  String _tab = 'events';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final pending = await DataService.instance.getPendingEvents();
    final allUsers = await DataService.instance.getAllUsers();
    if (!mounted) return;
    setState(() {
      _pendingEvents = pending;
      _pendingOrganizers = allUsers.where((u) => u.isPendingOrganizer).toList();
      _loading = false;
    });
  }

  Future<void> _approve(EventItem evt) async {
    try {
      await DataService.instance.approveEvent(evt.id);
      Get.find<ToastController>().success('Event Approved', '"${evt.title}" is now published.');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Action Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _reject(EventItem evt) async {
    try {
      await DataService.instance.rejectEvent(evt.id, 'Content does not align with community safety standards.');
      Get.find<ToastController>().success('Event Rejected', '"${evt.title}" was rejected.');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Action Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _approveOrganizer(AppUser user) async {
    try {
      await DataService.instance.approveOrganizer(user.id);
      Get.find<ToastController>().success('Organizer Approved', '${user.name} now has organizer privileges.');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Error', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [const Icon(LucideIcons.checkSquare, size: 17, color: AppColors.forest), const SizedBox(width: 7), Text('Approvals Queue', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                const SizedBox(height: 3),
                Text('${_pendingEvents.length + _pendingOrganizers.length} items awaiting your decision', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.stone200.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(child: _segChip('events', 'Events', _pendingEvents.length)),
                    Expanded(child: _segChip('organizers', 'Host Requests', _pendingOrganizers.length)),
                  ]),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              color: AppColors.forest,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
                child: _tab == 'events' ? _eventsList() : _organizersList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segChip(String id, String label, int count) {
    final selected = _tab == id;
    return InkWell(
      onTap: () => setState(() => _tab = id),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: selected ? AppColors.forest : AppColors.stone600)),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: selected ? AppColors.forest : AppColors.stone300, borderRadius: BorderRadius.circular(999)), child: Text('$count', style: AppText.body(size: 9, weight: FontWeight.w800, color: selected ? Colors.white : AppColors.stone700))),
          ],
        ]),
      ),
    );
  }

  Widget _eventsList() {
    if (_pendingEvents.isEmpty) {
      return const EmptyState(icon: LucideIcons.fileCheck, title: 'All Caught Up', description: 'No pending event submissions to review right now.');
    }
    return Column(children: [
      for (int i = 0; i < _pendingEvents.length; i++)
        Padding(padding: EdgeInsets.only(bottom: i == _pendingEvents.length - 1 ? 0 : 10), child: _pendingEventCard(_pendingEvents[i]).animate(delay: (i * 30).ms).fadeIn(duration: 250.ms)),
    ]);
  }

  Widget _organizersList() {
    if (_pendingOrganizers.isEmpty) {
      return const EmptyState(icon: LucideIcons.shieldCheck, title: 'No Pending Requests', description: 'No members are currently waiting on organizer verification.');
    }
    return Column(children: [
      for (int i = 0; i < _pendingOrganizers.length; i++)
        Padding(padding: EdgeInsets.only(bottom: i == _pendingOrganizers.length - 1 ? 0 : 8), child: _organizerReqCard(_pendingOrganizers[i]).animate(delay: (i * 30).ms).fadeIn(duration: 250.ms)),
    ]);
  }

  Widget _pendingEventCard(EventItem evt) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(evt.imageUrl, width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 64, height: 64, color: AppColors.stone100))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)), child: Text(evt.category.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800))),
                const SizedBox(height: 4),
                Text(evt.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
                Text('Host: ${evt.organizerName}', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                Text('${evt.date} · ${evt.venueName}', style: AppText.body(size: 10.5, color: AppColors.stone500)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.stone100),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: AppButton.secondary(
                label: 'Reject',
                size: AppButtonSize.sm,
                onPressed: () => ConfirmDialog.show(
                  context,
                  variant: ConfirmVariant.danger,
                  title: 'Reject Event?',
                  description: '"${evt.title}" will be declined and the organizer notified.',
                  confirmText: 'Reject Event',
                  onConfirm: () => _reject(evt),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: AppButton.primary(label: 'Approve', size: AppButtonSize.sm, onPressed: () => _approve(evt))),
          ]),
        ],
      ),
    );
  }

  Widget _organizerReqCard(AppUser u) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
      child: Row(children: [
        UserAvatar(url: u.avatarUrl, size: 38),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(u.name, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)), Text(u.email, style: AppText.body(size: 10.5, color: AppColors.stone500))])),
        AppButton.primary(label: 'Approve Host', size: AppButtonSize.sm, onPressed: () => _approveOrganizer(u)),
      ]),
    );
  }
}
