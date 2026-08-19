import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/guest_gate.dart';
import '../../widgets/status_badge.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  EventItem? _event;
  Registration? _existingRegistration;
  bool _isFavorite = false;
  bool _loading = true;
  bool _registering = false;
  bool _registerSuccess = false;

  String? get _eventId => Get.find<NavigationController>().screenParams['eventId'];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final id = _eventId;
    if (id == null) return;
    setState(() => _loading = true);
    final evt = await DataService.instance.getEventById(id);
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    Registration? foundReg;
    bool isFav = false;
    if (user != null && evt != null) {
      final regs = await DataService.instance.getRegistrationsByUser(user.id);
      isFav = await DataService.instance.isFavorite(user.id, evt.id);
      try {
        foundReg = regs.firstWhere((r) => r.eventId == evt.id && r.status != RegistrationStatus.cancelled);
      } catch (_) {
        foundReg = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _event = evt;
      _existingRegistration = foundReg;
      _isFavorite = isFav;
      _loading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    final evt = _event;
    if (user == null || evt == null) return;
    if (GuestGate.block(context, action: 'save favorites')) return;
    final fav = await DataService.instance.toggleFavorite(user.id, evt.id);
    setState(() => _isFavorite = fav);
    final title = evt.title.length > 35 ? '${evt.title.substring(0, 35)}...' : evt.title;
    Get.find<ToastController>().info(fav ? 'Saved to Favorites' : 'Removed from Favorites', '"$title"');
  }

  Future<void> _register() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    final evt = _event;
    if (user == null || evt == null) return;
    if (GuestGate.block(context, action: 'register for events')) return;

    setState(() => _registering = true);
    try {
      final reg = await DataService.instance.registerForEvent(user.id, evt.id, userName: user.name, userEmail: user.email, userPhone: user.phone);
      setState(() => _registerSuccess = true);
      Get.find<ToastController>().success('Registration Successful!', 'Pass reserved for ${evt.title}');
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      Get.find<NavigationController>().navigate(AppScreen.registrationConfirm, {'registrationId': reg.id, 'eventId': evt.id});
    } catch (err) {
      Get.find<ToastController>().error('Registration Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  void _share() {
    Get.find<ToastController>().success('Link Copied', 'Event link copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final auth = Get.find<AuthController>();

    if (_loading) {
      return Container(
        color: AppColors.screenBg,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: AppColors.forest),
      );
    }

    final event = _event;
    if (event == null) {
      return Container(
        color: AppColors.screenBg,
        alignment: Alignment.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Event not found.', style: AppText.body(size: 13, weight: FontWeight.w700, color: AppColors.stone700)),
          const SizedBox(height: 12),
          AppButton.primary(label: 'Go Back', onPressed: nav.goBack),
        ]),
      );
    }

    final availableSpots = (event.capacity - event.registeredCount).clamp(0, event.capacity);
    final capacityPercent = event.capacity > 0 ? ((event.registeredCount / event.capacity) * 100).clamp(0, 100).round() : 0;
    final isFull = availableSpots == 0;
    final isCompleted = event.status == EventStatus.completed;
    final isCancelled = event.status == EventStatus.cancelled;
    final isRegistered = _existingRegistration != null;

    String dateFormatted = event.date;
    try {
      dateFormatted = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.parse(event.date));
    } catch (_) {}

    return Container(
      color: AppColors.screenBg,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 288,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        event.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Container(
                          color: AppColors.forest,
                          alignment: Alignment.center,
                          child: Icon(
                            event.category == 'Technology'
                                ? LucideIcons.laptop
                                : (event.category == 'Music & Nightlife'
                                    ? LucideIcons.music
                                    : LucideIcons.calendar),
                            size: 64,
                            color: AppColors.emerald300.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.85), Colors.black.withValues(alpha: 0.3), Colors.black.withValues(alpha: 0.5)])),
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _circleBtn(LucideIcons.arrowLeft, nav.goBack),
                            Row(children: [
                              _circleBtn(LucideIcons.share2, _share),
                              const SizedBox(width: 8),
                              if (auth.currentRole == UserRole.attendee)
                                InkWell(
                                  onTap: _toggleFavorite,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: _isFavorite ? AppColors.rose500 : Colors.black.withValues(alpha: 0.4)),
                                    alignment: Alignment.center,
                                    child: Icon(LucideIcons.heart, size: 19, color: Colors.white, fill: _isFavorite ? 1 : 0),
                                  ),
                                ),
                            ]),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(999)),
                              child: Text(event.category.toUpperCase(), style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.forest, letterSpacing: 0.4)),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(status: event.status.label),
                          ]),
                          const SizedBox(height: 8),
                          Text(event.title, style: AppText.display(size: 21, weight: FontWeight.w700, color: AppColors.cream, height: 1.2)),
                        ]),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isCancelled)
                        Container(
                          margin: const EdgeInsets.only(bottom: 18),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: AppColors.rose50, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFDA4AF))),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Icon(LucideIcons.triangleAlert, size: 18, color: AppColors.rose600),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('This event has been cancelled.', style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.rose900)),
                                const SizedBox(height: 3),
                                Text(event.cancellationReason ?? 'The organizer had to cancel this event.', style: AppText.body(size: 11.5, color: AppColors.rose700, height: 1.4)),
                              ]),
                            ),
                          ]),
                        ),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                        child: Column(children: [
                          _logisticsRow(LucideIcons.calendar, dateFormatted, '${event.time}${event.endTime != null && event.endTime!.isNotEmpty ? ' – ${event.endTime}' : ''}'),
                          const SizedBox(height: 12),
                          Container(height: 1, color: AppColors.stone100),
                          const SizedBox(height: 12),
                          _logisticsRow(LucideIcons.mapPin, event.venueName, event.location),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('ADMISSION', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5)),
                                Text(event.price == 0 ? 'Free Entry' : '\$${event.price.toStringAsFixed(0)}', style: AppText.display(size: 17, weight: FontWeight.w700, color: AppColors.forest)),
                              ]),
                              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text('AVAILABILITY', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5)),
                                Text('${event.registeredCount} / ${event.capacity} Spots Filled', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone800)),
                              ]),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(value: capacityPercent / 100, minHeight: 7, backgroundColor: AppColors.stone100, valueColor: AlwaysStoppedAnimation(capacityPercent >= 95 ? AppColors.rose500 : (capacityPercent >= 75 ? AppColors.amber500 : AppColors.forest))),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.stone200)),
                        child: Row(
                          children: [
                            Container(width: 44, height: 44, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.forest), alignment: Alignment.center, child: Text(event.organizerName.isNotEmpty ? event.organizerName[0] : '?', style: AppText.display(size: 15, weight: FontWeight.w700, color: Colors.white))),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('HOSTED BY', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5)),
                                Text(event.organizerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                              ]),
                            ),
                            const SizedBox(width: 8),
                            Row(children: [
                              InkWell(onTap: () => launchUrl(Uri.parse('mailto:${event.contactEmail}')), child: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: AppColors.stone100, borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.mail, size: 16, color: AppColors.stone700))),
                              if (event.contactPhone != null && event.contactPhone!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                InkWell(onTap: () => launchUrl(Uri.parse('tel:${event.contactPhone}')), child: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: AppColors.stone100, borderRadius: BorderRadius.circular(12)), child: const Icon(LucideIcons.phone, size: 16, color: AppColors.stone700))),
                              ],
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('About this Experience', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                          const SizedBox(height: 8),
                          Text(event.description, style: AppText.body(size: 12, color: AppColors.stone600, height: 1.5)),
                        ]),
                      ),
                      if (event.rules != null && event.rules!.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              const Icon(LucideIcons.shield, size: 15, color: AppColors.forest),
                              const SizedBox(width: 6),
                              Text('Guidelines & Entry Rules', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                            ]),
                            const SizedBox(height: 8),
                            Text(event.rules!, style: AppText.body(size: 12, color: AppColors.stone600, height: 1.5)),
                          ]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 14 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(color: AppColors.creamCard.withValues(alpha: 0.97), border: const Border(top: BorderSide(color: AppColors.stone200)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, -4))]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('TICKET PRICE', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone500, letterSpacing: 0.5)),
                    Text(event.price == 0 ? 'Free' : '\$${event.price.toStringAsFixed(0)}', style: AppText.display(size: 19, weight: FontWeight.w700, color: AppColors.forest)),
                  ]),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: isRegistered
                        ? AppButton.primary(label: 'View My Pass', icon: LucideIcons.ticket, size: AppButtonSize.lg, onPressed: () => nav.navigate(AppScreen.qrPass, {'registrationId': _existingRegistration!.id}))
                        : isCompleted
                            ? AppButton.secondary(label: 'Leave Feedback', icon: LucideIcons.star, size: AppButtonSize.lg, onPressed: () {
                                if (GuestGate.block(context, action: 'leave feedback')) return;
                                nav.navigate(AppScreen.leaveFeedback, {'eventId': event.id});
                              })
                            : isCancelled
                                ? _disabledPill('Event Cancelled')
                                : isFull
                                    ? _disabledPill('Capacity Reached')
                                    : AppButton.primary(label: _registerSuccess ? 'Spot Reserved!' : 'Register Now', icon: _registerSuccess ? LucideIcons.checkCircle2 : LucideIcons.ticket, size: AppButtonSize.lg, loading: _registering, onPressed: _register),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _disabledPill(String label) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(color: AppColors.stone200, borderRadius: BorderRadius.circular(18)),
        alignment: Alignment.center,
        child: Text(label, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone500)),
      );

  Widget _circleBtn(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.4)), alignment: Alignment.center, child: Icon(icon, size: 19, color: Colors.white)),
      );

  Widget _logisticsRow(IconData icon, String title, String subtitle) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: Icon(icon, size: 18, color: AppColors.forest)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.body(size: 11.5, color: AppColors.stone500)),
            ]),
          ),
        ],
      );
}
