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
import '../../widgets/buttons.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';

class OrganizerDashboardScreen extends StatefulWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  State<OrganizerDashboardScreen> createState() => _OrganizerDashboardScreenState();
}

class _OrganizerDashboardScreenState extends State<OrganizerDashboardScreen> {
  List<EventItem> _myEvents = [];
  List<Registration> _registrations = [];
  List<Feedback> _feedbacks = [];
  bool _loading = true;
  bool _exporting = false;

  Future<void> _exportToExcel() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null || _exporting) return;
    setState(() => _exporting = true);
    try {
      final bytes = await ExportService.buildOrganizerWorkbook(user.id);
      await ExportService.shareWorkbook(bytes, 'eventease-my-events');
      Get.find<ToastController>().success('Export Ready', 'Your events, registrations, and feedback are ready to save.');
    } catch (err) {
      Get.find<ToastController>().error('Export Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    setState(() => _loading = true);
    final events = await DataService.instance.getEventsByOrganizer(user.id);
    final eventIds = events.map((e) => e.id).toSet();
    final allRegs = await DataService.instance.getAllRegistrations();
    final allFeedbacks = await DataService.instance.getAllFeedback();
    if (!mounted) return;
    setState(() {
      _myEvents = events;
      _registrations = allRegs.where((r) => eventIds.contains(r.eventId)).toList();
      _feedbacks = allFeedbacks.where((f) => eventIds.contains(f.eventId)).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final activeEvents = _myEvents.where((e) => e.status == EventStatus.approved).length;
    final totalRegs = _registrations.where((r) => r.status != RegistrationStatus.cancelled).length;
    final checkedIn = _registrations.where((r) => r.status == RegistrationStatus.attended).length;
    final attendanceRate = totalRegs > 0 ? ((checkedIn / totalRegs) * 100).round() : 0;
    final avgRating = _feedbacks.isEmpty ? '5.0' : (_feedbacks.map((f) => f.rating).reduce((a, b) => a + b) / _feedbacks.length).toStringAsFixed(1);

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.forestDark, AppColors.forest],
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ORGANIZER PORTAL', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald300, letterSpacing: 0.5)),
                      const SizedBox(height: 3),
                      Text('Host Dashboard', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _exporting ? null : _exportToExcel,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                      child: _exporting
                          ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.emerald200))
                          : const Icon(LucideIcons.fileSpreadsheet, size: 16, color: AppColors.emerald200),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => nav.navigate(AppScreen.attendanceScanner),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.qrCode, size: 15, color: AppColors.emerald200), const SizedBox(width: 6), Text('Scan Pass', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.emerald200))]),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      StatCard(label: 'Total Events', value: '${_myEvents.length}', subtext: '$activeEvents Active / Approved', icon: LucideIcons.calendar, onTap: () => nav.setActiveTab('my-events')),
                      StatCard(label: 'Registered', value: '$totalRegs', subtext: 'Across all events', icon: LucideIcons.users, onTap: () => nav.setActiveTab('participants')),
                      StatCard(label: 'Checked In', value: '$checkedIn', subtext: '$attendanceRate% Turnout rate', icon: LucideIcons.checkCircle2, iconColor: AppColors.emerald600, trend: '$attendanceRate%', onTap: () => nav.navigate(AppScreen.attendanceScanner)),
                      StatCard(label: 'Avg Feedback', value: '$avgRating ★', subtext: 'From ${_feedbacks.length} reviews', icon: LucideIcons.star, iconColor: AppColors.amber500, onTap: () => nav.navigate(AppScreen.organizerFeedback)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Ready to host another gathering?', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
                          const SizedBox(height: 3),
                          Text('Draft details, configure tickets, and submit for instant approval.', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                        ]),
                      ),
                      const SizedBox(width: 10),
                      AppButton.primary(label: 'Create', icon: LucideIcons.plus, size: AppButtonSize.sm, onPressed: () => nav.navigate(AppScreen.createEvent)),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [const Icon(LucideIcons.trendingUp, size: 15, color: AppColors.forest), const SizedBox(width: 6), Text('Live Attendance Summary', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                          Text('$checkedIn / $totalRegs Admitted', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.stone500)),
                        ]),
                        const SizedBox(height: 10),
                        ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: attendanceRate / 100, minHeight: 10, backgroundColor: AppColors.stone100, valueColor: const AlwaysStoppedAnimation(AppColors.forest))),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.forest)), const SizedBox(width: 6), Text('Checked In ($checkedIn)', style: AppText.body(size: 10.5, color: AppColors.stone600))]),
                          Row(children: [Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.stone200)), const SizedBox(width: 6), Text('Pending Arrival (${(totalRegs - checkedIn).clamp(0, totalRegs)})', style: AppText.body(size: 10.5, color: AppColors.stone600))]),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Recent Registrations', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                    InkWell(onTap: () => nav.setActiveTab('participants'), child: Row(mainAxisSize: MainAxisSize.min, children: [Text('View all', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.forest)), const Icon(LucideIcons.chevronRight, size: 13, color: AppColors.forest)])),
                  ]),
                  const SizedBox(height: 10),
                  if (_registrations.isEmpty)
                    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)), alignment: Alignment.center, child: Text('No registrations recorded yet.', style: AppText.body(size: 11.5, color: AppColors.stone500)))
                  else
                    Column(
                      children: [
                        for (final reg in _registrations.take(5))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
                              child: Row(children: [
                                Container(width: 34, height: 34, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald100), alignment: Alignment.center, child: Text(reg.userName.isNotEmpty ? reg.userName[0] : '?', style: AppText.display(size: 12, weight: FontWeight.w700, color: AppColors.forest))),
                                const SizedBox(width: 10),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(reg.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.stone900)), Text(reg.eventTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10, color: AppColors.stone500))])),
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(reg.ticketCode, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.stone600)), const SizedBox(height: 3), StatusBadge(status: reg.status.label)]),
                              ]),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
