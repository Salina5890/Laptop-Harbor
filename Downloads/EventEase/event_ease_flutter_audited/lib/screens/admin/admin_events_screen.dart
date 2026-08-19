import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';


class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  List<EventItem> _events = [];
  bool _loading = true;
  String _statusFilter = 'all';
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await DataService.instance.getAllEvents();
    if (!mounted) return;
    setState(() {
      _events = all;
      _loading = false;
    });
  }

  Map<String, int> get _counts => {
        'all': _events.length,
        'pending': _events.where((e) => e.status == EventStatus.pending).length,
        'approved': _events.where((e) => e.status == EventStatus.approved).length,
        'completed': _events.where((e) => e.status == EventStatus.completed).length,
        'rejected': _events.where((e) => e.status == EventStatus.rejected).length,
        'cancelled': _events.where((e) => e.status == EventStatus.cancelled).length,
      };

  List<EventItem> get _filtered {
    final q = _search.toLowerCase().trim();
    return _events.where((e) {
      final matchesStatus = _statusFilter == 'all' || e.status.label == _statusFilter;
      final matchesQuery = q.isEmpty || e.title.toLowerCase().contains(q) || e.organizerName.toLowerCase().contains(q) || e.category.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _cancelEvent(EventItem evt) async {
    try {
      await DataService.instance.cancelEvent(evt.id, 'Cancelled by platform administration.');
      Get.find<ToastController>().success('Event Cancelled', '"${evt.title}" has been cancelled and attendees notified.');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Action Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final counts = _counts;
    final filtered = _filtered;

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
                Row(children: [const Icon(LucideIcons.calendarCheck, size: 17, color: AppColors.forest), const SizedBox(width: 7), Text('All Platform Events', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                const SizedBox(height: 3),
                Text('${counts['all']} total · ${counts['approved']} live', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                const SizedBox(height: 10),
                if (counts['pending']! > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => nav.setActiveTab('approvals'),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(color: AppColors.amber50, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFCD34D))),
                        child: Row(children: [
                          const Icon(LucideIcons.fileClock, size: 14, color: AppColors.amber800),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${counts['pending']} event${counts['pending'] == 1 ? '' : 's'} awaiting approval', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.amber900))),
                          const Icon(LucideIcons.chevronRight, size: 14, color: AppColors.amber800),
                        ]),
                      ),
                    ),
                  ),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)),
                  child: Row(children: [
                    const Icon(LucideIcons.search, size: 14, color: AppColors.stone400),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _searchCtrl, onChanged: (v) => setState(() => _search = v), style: AppText.body(size: 11.5), decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search by title, host, or category...', hintStyle: AppText.body(size: 11.5, color: AppColors.stone400)))),
                  ]),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _statusChip('all', 'All', counts['all']!),
                    const SizedBox(width: 6),
                    _statusChip('pending', 'Pending', counts['pending']!),
                    const SizedBox(width: 6),
                    _statusChip('approved', 'Approved', counts['approved']!),
                    const SizedBox(width: 6),
                    _statusChip('completed', 'Completed', counts['completed']!),
                    const SizedBox(width: 6),
                    _statusChip('rejected', 'Rejected', counts['rejected']!),
                    const SizedBox(width: 6),
                    _statusChip('cancelled', 'Cancelled', counts['cancelled']!),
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
                child: filtered.isEmpty
                    ? const EmptyState(icon: LucideIcons.calendarX, title: 'No Events Found', description: 'No events match the current search and filter.')
                    : Column(children: [
                        for (int i = 0; i < filtered.length; i++)
                          Padding(padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 10), child: _eventCard(filtered[i]).animate(delay: (i * 20).ms).fadeIn(duration: 220.ms)),
                      ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String id, String label, int count) {
    final selected = _statusFilter == id;
    return InkWell(
      onTap: () => setState(() => _statusFilter = id),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: selected ? AppColors.forest : AppColors.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: selected ? AppColors.forest : AppColors.stone200)),
        child: Text('$label ($count)', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.stone600)),
      ),
    );
  }

  Widget _eventCard(EventItem evt) {
    final canCancel = evt.status == EventStatus.approved;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(evt.imageUrl, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 56, height: 56, color: AppColors.stone100))),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(evt.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
                Text('Host: ${evt.organizerName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
                Text('${evt.date} · ${evt.venueName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
              ]),
            ),
            StatusBadge(status: evt.status.label),
          ]),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.stone100),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: Row(children: [
                const Icon(LucideIcons.users, size: 12, color: AppColors.stone400),
                const SizedBox(width: 4),
                Text('${evt.registeredCount}/${evt.capacity}', style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.stone600)),
                const SizedBox(width: 10),
                const Icon(LucideIcons.tag, size: 12, color: AppColors.stone400),
                const SizedBox(width: 4),
                Flexible(child: Text(evt.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone600))),
              ]),
            ),
            if (canCancel) const SizedBox(width: 8),
            if (canCancel)
              InkWell(
                onTap: () => ConfirmDialog.show(
                  context,
                  variant: ConfirmVariant.danger,
                  title: 'Cancel Event?',
                  description: '"${evt.title}" will be cancelled and all confirmed attendees notified.',
                  confirmText: 'Cancel Event',
                  onConfirm: () => _cancelEvent(evt),
                ),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: AppColors.rose50, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFDA4AF))), child: Text('Cancel', style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.rose700))),
              ),
          ]),
        ],
      ),
    );
  }
}
