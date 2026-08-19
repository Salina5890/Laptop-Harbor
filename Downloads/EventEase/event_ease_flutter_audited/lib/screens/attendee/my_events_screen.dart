import 'package:flutter/material.dart' hide Feedback;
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
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';

enum _RegTab { upcoming, completed, cancelled }

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  List<Registration> _registrations = [];
  List<Feedback> _userFeedbacks = [];
  _RegTab _tab = _RegTab.upcoming;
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
    final regs = await DataService.instance.getRegistrationsByUser(user.id);
    final fbs = await DataService.instance.getFeedbackByUser(user.id);
    if (!mounted) return;
    setState(() {
      _registrations = regs;
      _userFeedbacks = fbs;
      _loading = false;
    });
  }

  Future<void> _cancelReg(Registration reg) async {
    await ConfirmDialog.show(
      context,
      variant: ConfirmVariant.danger,
      title: 'Cancel Ticket Reservation?',
      description: 'Are you sure you want to cancel your pass for "${reg.eventTitle}"? Your spot will be released to the public.',
      confirmText: 'Yes, Cancel Pass',
      cancelText: 'Keep Pass',
      onConfirm: () async {
        try {
          await DataService.instance.cancelRegistration(reg.id);
          Get.find<ToastController>().success('Ticket Cancelled', 'Your reservation for ${reg.eventTitle} was cancelled.');
          await _load();
        } catch (err) {
          Get.find<ToastController>().error('Cancellation Failed', err.toString().replaceFirst('Exception: ', ''));
        }
      },
    );
  }

  List<Registration> get _filtered {
    return _registrations.where((r) {
      switch (_tab) {
        case _RegTab.upcoming:
          return r.status == RegistrationStatus.confirmed;
        case _RegTab.completed:
          return r.status == RegistrationStatus.attended;
        case _RegTab.cancelled:
          return r.status == RegistrationStatus.cancelled;
      }
    }).toList();
  }

  int _countFor(_RegTab tab) => _registrations.where((r) {
        switch (tab) {
          case _RegTab.upcoming:
            return r.status == RegistrationStatus.confirmed;
          case _RegTab.completed:
            return r.status == RegistrationStatus.attended;
          case _RegTab.cancelled:
            return r.status == RegistrationStatus.cancelled;
        }
      }).length;

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final feedbackGiven = _userFeedbacks.map((f) => f.eventId).toSet();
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
                  Row(children: [
                    const Icon(LucideIcons.ticket, size: 18, color: AppColors.forest),
                    const SizedBox(width: 8),
                    Text('My Passes & Wallet', style: AppText.display(size: 15, weight: FontWeight.w700, color: AppColors.stone900)),
                  ]),
                  Text('${_registrations.length} Total Passes', style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.stone500)),
                ]),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.stone200.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    for (final t in _RegTab.values) Expanded(child: _tabBtn(t)),
                  ]),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
              child: _loading
                  ? Column(children: [
                      Container(height: 128, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200))),
                    ])
                  : filtered.isEmpty
                      ? EmptyState(
                          icon: LucideIcons.ticket,
                          title: _tab == _RegTab.upcoming ? 'No upcoming passes' : (_tab == _RegTab.completed ? 'No attended events yet' : 'No cancelled registrations'),
                          description: _tab == _RegTab.upcoming
                              ? 'Discover fascinating gatherings, exhibitions, and talks.'
                              : (_tab == _RegTab.completed ? 'Events you attend and check into will show here with verified digital certificates.' : 'You have no cancelled tickets.'),
                          actionLabel: _tab == _RegTab.upcoming ? 'Explore Events' : null,
                          onAction: _tab == _RegTab.upcoming ? () => nav.setActiveTab('discover') : null,
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < filtered.length; i++)
                              Padding(
                                padding: EdgeInsets.only(bottom: i == filtered.length - 1 ? 0 : 14),
                                child: _regCard(filtered[i], feedbackGiven.contains(filtered[i].eventId)).animate(delay: (i * 40).ms).fadeIn(duration: 300.ms),
                              ),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(_RegTab t) {
    final selected = _tab == t;
    final label = switch (t) { _RegTab.upcoming => 'Upcoming', _RegTab.completed => 'Completed', _RegTab.cancelled => 'Cancelled' };
    return InkWell(
      onTap: () => setState(() => _tab = t),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: selected ? AppColors.forest : AppColors.stone600)),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(color: selected ? AppColors.forest : AppColors.stone300, borderRadius: BorderRadius.circular(999)),
            child: Text('${_countFor(t)}', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: selected ? Colors.white : AppColors.stone700)),
          ),
        ]),
      ),
    );
  }

  Widget _regCard(Registration reg, bool hasFeedback) {
    final nav = Get.find<NavigationController>();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InkWell(
              onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': reg.eventId}),
              child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(reg.eventImageUrl, width: 76, height: 76, fit: BoxFit.cover)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)), child: Text(reg.eventCategory.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800))),
                  StatusBadge(status: reg.status.label),
                ]),
                const SizedBox(height: 5),
                InkWell(
                  onTap: () => nav.navigate(AppScreen.eventDetails, {'eventId': reg.eventId}),
                  child: Text(reg.eventTitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.display(size: 13, weight: FontWeight.w700, color: AppColors.stone900, height: 1.25)),
                ),
                const SizedBox(height: 6),
                Row(children: [const Icon(LucideIcons.calendar, size: 12, color: AppColors.forest), const SizedBox(width: 5), Text('${reg.eventDate} · ${reg.eventTime}', style: AppText.body(size: 10.5, color: AppColors.stone500))]),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(LucideIcons.mapPin, size: 12, color: AppColors.stone400),
                  const SizedBox(width: 5),
                  Expanded(child: Text(reg.eventVenueName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone500))),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.stone100),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(reg.ticketCode, style: AppText.body(size: 10.5, weight: FontWeight.w800, color: AppColors.forest)),
              Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                if (reg.status == RegistrationStatus.confirmed) ...[
                  InkWell(onTap: () => _cancelReg(reg), child: Text('Cancel', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.rose700))),
                  AppButton.primary(label: 'View Pass', icon: LucideIcons.qrCode, size: AppButtonSize.sm, onPressed: () => nav.navigate(AppScreen.qrPass, {'registrationId': reg.id})),
                ],
                if (reg.status == RegistrationStatus.attended) ...[
                  hasFeedback
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(10)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.checkCircle2, size: 12, color: AppColors.emerald600), const SizedBox(width: 4), Text('Reviewed', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald800))]),
                        )
                      : AppButton.secondary(label: 'Review', icon: LucideIcons.star, size: AppButtonSize.sm, onPressed: () => nav.navigate(AppScreen.leaveFeedback, {'eventId': reg.eventId})),
                  AppButton.primary(label: 'Certificate', icon: LucideIcons.award, size: AppButtonSize.sm, onPressed: () => nav.navigate(AppScreen.digitalCertificate, {'registrationId': reg.id})),
                ],
                if (reg.status == RegistrationStatus.cancelled) Text('Cancelled', style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.stone400)),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
