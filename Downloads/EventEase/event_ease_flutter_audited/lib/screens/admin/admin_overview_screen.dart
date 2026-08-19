import 'package:flutter/material.dart' hide Feedback;
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../services/export_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/stat_card.dart';


class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  List<EventItem> _pendingEvents = [];
  List<AppUser> _users = [];
  List<EventItem> _events = [];
  List<Registration> _registrations = [];
  bool _loading = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _exportToExcel() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final bytes = await ExportService.buildAdminWorkbook();
      await ExportService.shareWorkbook(bytes, 'eventease-platform-data');
      Get.find<ToastController>().success('Export Ready', 'Users, events, registrations, feedback, and messages are ready to save.');
    } catch (err) {
      Get.find<ToastController>().error('Export Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final pending = await DataService.instance.getPendingEvents();
    final allUsers = await DataService.instance.getAllUsers();
    final allEvents = await DataService.instance.getAllEvents();
    final allRegs = await DataService.instance.getAllRegistrations();
    if (!mounted) return;
    setState(() {
      _pendingEvents = pending;
      _users = allUsers;
      _events = allEvents;
      _registrations = allRegs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final auth = Get.find<AuthController>();
    final admin = auth.currentUser.value;

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final pendingOrganizers = _users.where((u) => u.isPendingOrganizer).toList();
    final approved = _events.where((e) => e.status == EventStatus.approved || e.status == EventStatus.completed).length;
    final rejected = _events.where((e) => e.status == EventStatus.rejected).length;
    final cancelled = _events.where((e) => e.status == EventStatus.cancelled).length;
    final decided = approved + rejected;
    final approvalRate = decided > 0 ? approved / decided : 1.0;

    final categoryCounts = <String, int>{};
    for (final e in _events) {
      categoryCounts[e.category] = (categoryCounts[e.category] ?? 0) + 1;
    }
    final topCategories = categoryCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxCategoryCount = topCategories.isEmpty ? 1 : topCategories.first.value;

    final activity = _buildActivity();

    return Container(
      color: AppColors.screenBg,
      child: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.forest,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.forestDark, AppColors.forest],
                  ),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('ADMINISTRATOR CONSOLE', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald300, letterSpacing: 0.5)),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _exporting ? null : _exportToExcel,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                            child: _exporting
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.emerald200))
                                : const Icon(LucideIcons.fileSpreadsheet, size: 15, color: AppColors.emerald200),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.emerald900.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(999), border: Border.all(color: AppColors.emerald700.withValues(alpha: 0.6))),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald400)),
                            const SizedBox(width: 5),
                            Text('LIVE', style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.emerald300, letterSpacing: 0.6)),
                          ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text('Welcome back${admin != null ? ', ${admin.name.split(' ').first}' : ''}.', style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream)),
                    const SizedBox(height: 3),
                    Text('Here is what is happening across EventEase right now.', style: AppText.body(size: 11.5, color: AppColors.stone300)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: _quickAction(LucideIcons.checkSquare, 'Approvals', _pendingEvents.length + pendingOrganizers.length, AppColors.amber600, () => nav.setActiveTab('approvals'))),
                      const SizedBox(width: 10),
                      Expanded(child: _quickAction(LucideIcons.users, 'Users', _users.length, const Color(0xFF2563EB), () => nav.setActiveTab('users'))),
                      const SizedBox(width: 10),
                      Expanded(child: _quickAction(LucideIcons.calendarCheck, 'Events', _events.length, AppColors.emerald600, () => nav.setActiveTab('events'))),
                      const SizedBox(width: 10),
                      Expanded(child: _quickAction(LucideIcons.userCog, 'Profile', null, AppColors.purple600, () => nav.setActiveTab('profile'))),
                    ]),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      children: [
                        StatCard(label: 'Pending Events', value: '${_pendingEvents.length}', subtext: 'Awaiting review', icon: LucideIcons.fileCheck, iconColor: AppColors.amber600, onTap: () => nav.setActiveTab('approvals')),
                        StatCard(label: 'Pending Hosts', value: '${pendingOrganizers.length}', subtext: 'Role requests', icon: LucideIcons.shieldCheck, iconColor: AppColors.purple600, onTap: () => nav.setActiveTab('approvals')),
                        StatCard(label: 'Total Events', value: '${_events.length}', subtext: 'On platform', icon: LucideIcons.calendarCheck, iconColor: AppColors.emerald600, onTap: () => nav.setActiveTab('events')),
                        StatCard(label: 'Total Members', value: '${_users.length}', subtext: 'Accounts', icon: LucideIcons.users, iconColor: const Color(0xFF2563EB), onTap: () => nav.setActiveTab('users')),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [const Icon(LucideIcons.activity, size: 15, color: AppColors.forest), const SizedBox(width: 6), Text('Platform Health', style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                            Text('${(approvalRate * 100).round()}% approval rate', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.stone500)),
                          ]),
                          const SizedBox(height: 4),
                          Text('${_registrations.length} total ticket registrations across all events', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(value: approvalRate, minHeight: 10, backgroundColor: AppColors.stone100, valueColor: const AlwaysStoppedAnimation(AppColors.emerald500)),
                          ),
                          const SizedBox(height: 14),
                          Row(children: [
                            _legendDot(AppColors.emerald500, 'Approved', approved),
                            const SizedBox(width: 16),
                            _legendDot(AppColors.rose500, 'Rejected', rejected),
                            const SizedBox(width: 16),
                            _legendDot(AppColors.orange700, 'Cancelled', cancelled),
                            const SizedBox(width: 16),
                            _legendDot(AppColors.amber500, 'Pending', _pendingEvents.length),
                          ]),
                        ],
                      ),
                    ),
                    if (topCategories.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [const Icon(LucideIcons.chartBar, size: 15, color: AppColors.forest), const SizedBox(width: 6), Text('Events by Category', style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                            const SizedBox(height: 14),
                            Column(children: [
                              for (final entry in topCategories.take(5))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _categoryBar(entry.key, entry.value, maxCategoryCount),
                                ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(children: [const Icon(LucideIcons.history, size: 15, color: AppColors.forest), const SizedBox(width: 6), Text('Recent Activity', style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                    const SizedBox(height: 10),
                    if (activity.isEmpty)
                      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)), alignment: Alignment.center, child: Text('No recent platform activity yet.', style: AppText.body(size: 11.5, color: AppColors.stone500)))
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)),
                        child: Column(children: [for (final a in activity) a]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActivity() {
    final items = <_ActivityEntry>[];
    for (final e in _events) {
      items.add(_ActivityEntry(
        time: e.createdAt,
        icon: e.status == EventStatus.pending ? LucideIcons.fileClock : LucideIcons.calendarPlus,
        iconColor: e.status == EventStatus.pending ? AppColors.amber600 : AppColors.emerald600,
        title: e.status == EventStatus.pending ? 'New event submitted' : 'Event "${e.title}" ${e.status.label}',
        subtitle: 'by ${e.organizerName}',
      ));
    }
    for (final u in _users) {
      items.add(_ActivityEntry(
        time: u.createdAt,
        icon: LucideIcons.userPlus,
        iconColor: const Color(0xFF2563EB),
        title: 'New member joined',
        subtitle: '${u.name} · ${u.role.label}',
      ));
    }
    items.sort((a, b) => b.time.compareTo(a.time));
    return items.take(6).map((e) => _activityRow(e)).toList();
  }

  Widget _activityRow(_ActivityEntry e) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        Container(width: 32, height: 32, decoration: BoxDecoration(color: e.iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(11)), alignment: Alignment.center, child: Icon(e.icon, size: 15, color: e.iconColor)),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.stone900)),
            Text(e.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
          ]),
        ),
        Text(_relativeTime(e.time), style: AppText.body(size: 9.5, weight: FontWeight.w600, color: AppColors.stone400)),
      ]),
    );
  }

  String _relativeTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 30) return '${diff.inDays}d ago';
      return '${(diff.inDays / 30).floor()}mo ago';
    } catch (_) {
      return '';
    }
  }

  Widget _quickAction(IconData icon, String label, int? badge, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: Icon(icon, size: 16, color: color)),
            if (badge != null && badge > 0)
              Positioned(
                top: -6,
                right: -6,
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: AppColors.rose500, borderRadius: BorderRadius.circular(999)), child: Text('$badge', style: AppText.body(size: 8.5, weight: FontWeight.w800, color: Colors.white))),
              ),
          ]),
          const SizedBox(height: 6),
          Text(label, style: AppText.body(size: 10, weight: FontWeight.w700, color: AppColors.stone700)),
        ]),
      ),
    );
  }

  Widget _legendDot(Color color, String label, int count) {
    return Expanded(
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 5),
        Expanded(child: Text('$label ($count)', overflow: TextOverflow.ellipsis, style: AppText.body(size: 10, color: AppColors.stone600))),
      ]),
    );
  }

  Widget _categoryBar(String category, int count, int max) {
    final fraction = max > 0 ? count / max : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Text(category, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.stone800))),
          const SizedBox(width: 8),
          Text('$count', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.forest)),
        ]),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: fraction, minHeight: 7, backgroundColor: AppColors.stone100, valueColor: const AlwaysStoppedAnimation(AppColors.forest)),
        ),
      ],
    );
  }
}

class _ActivityEntry {
  final String time;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  _ActivityEntry({required this.time, required this.icon, required this.iconColor, required this.title, required this.subtitle});
}
