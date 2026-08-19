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
import '../../widgets/confirm_dialog.dart';
import '../../widgets/success_alert.dart';
import '../../widgets/status_badge.dart';

class OrganizerParticipantsScreen extends StatefulWidget {
  const OrganizerParticipantsScreen({super.key});

  @override
  State<OrganizerParticipantsScreen> createState() => _OrganizerParticipantsScreenState();
}

class _OrganizerParticipantsScreenState extends State<OrganizerParticipantsScreen> {
  List<Registration> _registrations = [];
  List<EventItem> _organizerEvents = [];
  String _selectedEventId = 'all';
  String _statusFilter = 'all';
  final _searchCtrl = TextEditingController();
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final param = Get.find<NavigationController>().screenParams['eventId'];
    if (param != null) _selectedEventId = param;
    _load();
  }

  Future<void> _load() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    setState(() => _loading = true);
    final events = await DataService.instance.getEventsByOrganizer(user.id);
    final ids = events.map((e) => e.id).toSet();
    final allRegs = await DataService.instance.getAllRegistrations();
    if (!mounted) return;
    setState(() {
      _organizerEvents = events;
      _registrations = allRegs.where((r) => ids.contains(r.eventId)).toList();
      _loading = false;
    });
  }

  List<Registration> get _scoped => _selectedEventId == 'all' ? _registrations : _registrations.where((r) => r.eventId == _selectedEventId).toList();

  Map<String, int> get _statusCounts {
    final s = _scoped;
    return {
      'all': s.length,
      'confirmed': s.where((r) => r.status == RegistrationStatus.confirmed).length,
      'attended': s.where((r) => r.status == RegistrationStatus.attended).length,
      'cancelled': s.where((r) => r.status == RegistrationStatus.cancelled).length,
    };
  }

  List<Registration> get _filtered {
    final q = _search.toLowerCase().trim();
    return _scoped.where((r) {
      final matchStatus = _statusFilter == 'all' || r.status.label == _statusFilter;
      final matchQuery = q.isEmpty || r.userName.toLowerCase().contains(q) || r.userEmail.toLowerCase().contains(q) || (r.userPhone ?? '').toLowerCase().contains(q) || r.ticketCode.toLowerCase().contains(q) || r.eventTitle.toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList()
      ..sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
  }

  Future<void> _checkIn(Registration reg) async {
    try {
      await DataService.instance.checkIn(reg.id);
      if (mounted) showSuccessAlert(context, '${reg.userName} checked in successfully');
      await _load();
    } catch (err) {
      Get.find<ToastController>().error('Check-in Failed', err.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _exportCsv() {
    final filtered = _filtered;
    if (filtered.isEmpty) {
      Get.find<ToastController>().info('No Data', 'No participants match the current filter to export.');
      return;
    }
    showSuccessAlert(context, 'Exported ${filtered.length} participant records');
  }

  void _showDetail(Registration reg) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
          decoration: const BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32))),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Container(width: 48, height: 48, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.forest), alignment: Alignment.center, child: Text(reg.userName.isNotEmpty ? reg.userName[0] : '?', style: AppText.display(size: 17, weight: FontWeight.w700, color: Colors.white))),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(reg.userName, style: AppText.display(size: 15.5, weight: FontWeight.w700, color: AppColors.stone900)),
                      Text('Attendee Details', style: AppText.body(size: 11, color: AppColors.stone500)),
                    ]),
                  ]),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(LucideIcons.circleX, size: 20, color: AppColors.stone400)),
                ]),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('CURRENT STATUS', style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.4)), const SizedBox(height: 5), StatusBadge(status: reg.status.label, small: false)]),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('PASS CODE', style: AppText.body(size: 9, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.4)),
                      const SizedBox(height: 5),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: AppColors.stone100, borderRadius: BorderRadius.circular(8)), child: Text(reg.ticketCode, style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.forest))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
                  child: Column(children: [
                    _detailRow(LucideIcons.mail, 'Email Address', reg.userEmail),
                    if (reg.userPhone != null && reg.userPhone!.isNotEmpty) _detailRow(LucideIcons.phone, 'Phone Number', reg.userPhone!),
                    _detailRow(LucideIcons.calendar, 'Event', '${reg.eventTitle}\n${reg.eventDate} · ${reg.eventTime}'),
                    _detailRow(LucideIcons.clock, 'Registration Date', reg.registeredAt, sub: reg.attendedAt != null ? 'Checked In: ${reg.attendedAt}' : null, isLast: true),
                  ]),
                ),
                const SizedBox(height: 16),
                if (reg.status == RegistrationStatus.confirmed)
                  AppButton.primary(
                    label: 'Confirm & Check In Attendee',
                    icon: LucideIcons.userCheck,
                    fullWidth: true,
                    onPressed: () {
                      Navigator.pop(ctx);
                      ConfirmDialog.show(
                        context,
                        title: 'Check In Participant?',
                        description: 'Admit "${reg.userName}" for "${reg.eventTitle}"? This marks their pass as verified and attended.',
                        confirmText: 'Confirm Check-In',
                        onConfirm: () => _checkIn(reg),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                AppButton.secondary(label: 'Close', fullWidth: true, onPressed: () => Navigator.pop(ctx)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {String? sub, bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.stone100))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 15, color: AppColors.stone400),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.stone400)),
            Text(value, style: AppText.body(size: 12, weight: FontWeight.w600, color: AppColors.stone900)),
            if (sub != null) Text(sub, style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.teal700)),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final counts = _statusCounts;
    final filtered = _filtered;

    return Container(
      color: AppColors.screenBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            color: AppColors.creamCard.withValues(alpha: 0.97),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [const Icon(LucideIcons.users, size: 17, color: AppColors.forest), const SizedBox(width: 7), Text('Participants Roster', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900))]),
                      Text('${counts['attended']} of ${(counts['all']! - counts['cancelled']!)} checked in', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    ]),
                  ),
                  InkWell(onTap: _exportCsv, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.download, size: 14, color: AppColors.stone600), const SizedBox(width: 5), Text('Export', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.stone700))]))),
                  InkWell(onTap: () => nav.navigate(AppScreen.attendanceScanner, {if (_selectedEventId != 'all') 'eventId': _selectedEventId}), child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(12)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.qrCode, size: 14, color: Colors.white), const SizedBox(width: 5), Text('Scan', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: Colors.white))]))),
                ]),
                const SizedBox(height: 10),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedEventId,
                      isExpanded: true,
                      icon: const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.stone400),
                      style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.stone800),
                      items: [
                        DropdownMenuItem(value: 'all', child: Text('All Hosted Events (${_organizerEvents.length})')),
                        for (final e in _organizerEvents) DropdownMenuItem(value: e.id, child: Text('${e.title} (${e.registeredCount}/${e.capacity})', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (v) => setState(() => _selectedEventId = v ?? 'all'),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.stone200.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    for (final s in ['all', 'confirmed', 'attended', 'cancelled']) Expanded(child: _statusChip(s, counts[s] ?? 0)),
                  ]),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)),
                  child: Row(children: [
                    const Icon(LucideIcons.search, size: 14, color: AppColors.stone400),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: _searchCtrl, onChanged: (v) => setState(() => _search = v), style: AppText.body(size: 11.5), decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search by name, email, or ticket code...', hintStyle: AppText.body(size: 11.5, color: AppColors.stone400)))),
                  ]),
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
                      ? Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)), child: Column(children: [const Icon(LucideIcons.users, size: 36, color: AppColors.stone400), const SizedBox(height: 8), Text('No Participants Found', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900))]))
                      : Column(
                          children: [
                            for (int i = 0; i < filtered.length; i++)
                              Padding(padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 10), child: _participantCard(filtered[i]).animate(delay: (i * 20).ms).fadeIn(duration: 250.ms)),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status, int count) {
    final selected = _statusFilter == status;
    final label = status == 'all' ? 'All' : (status[0].toUpperCase() + status.substring(1));
    return InkWell(
      onTap: () => setState(() => _statusFilter = status),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.body(size: 10.5, weight: FontWeight.w700, color: selected ? AppColors.forest : AppColors.stone600)),
          const SizedBox(height: 2),
          Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: selected ? AppColors.forest : AppColors.stone300, borderRadius: BorderRadius.circular(999)), child: Text('$count', style: AppText.body(size: 9, weight: FontWeight.w800, color: selected ? Colors.white : AppColors.stone700))),
        ]),
      ),
    );
  }

  Widget _participantCard(Registration reg) {
    return InkWell(
      onTap: () => _showDetail(reg),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 38, height: 38, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald100), alignment: Alignment.center, child: Text(reg.userName.isNotEmpty ? reg.userName[0].toUpperCase() : '?', style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.forest))),
              const SizedBox(width: 11),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(reg.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                  Text(reg.userEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500)),
                  Text(reg.eventTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald800)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [StatusBadge(status: reg.status.label), const SizedBox(height: 4), Text(reg.ticketCode, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.stone600))]),
            ]),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.only(top: 8), decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.stone100))), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Reg: ${reg.registeredAt.length >= 10 ? reg.registeredAt.substring(0, 10) : reg.registeredAt}', style: AppText.body(size: 10, color: AppColors.stone500)),
              if (reg.status == RegistrationStatus.confirmed)
                InkWell(
                  onTap: () => ConfirmDialog.show(context, title: 'Check In Participant?', description: 'Admit "${reg.userName}" for "${reg.eventTitle}"?', confirmText: 'Confirm Check-In', onConfirm: () => _checkIn(reg)),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFA7F3D0))), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.userCheck, size: 13, color: AppColors.forest), const SizedBox(width: 4), Text('Check In', style: AppText.body(size: 10.5, weight: FontWeight.w800, color: AppColors.forest))])),
                )
              else if (reg.status == RegistrationStatus.attended)
                Text('Checked In', style: AppText.body(size: 10, weight: FontWeight.w700, color: AppColors.teal800))
              else
                Text('Pass Cancelled', style: AppText.body(size: 10, weight: FontWeight.w700, color: AppColors.orange700)),
            ])),
          ],
        ),
      ),
    );
  }
}
