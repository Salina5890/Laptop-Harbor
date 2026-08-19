import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/buttons.dart';

class RegistrationConfirmationScreen extends StatefulWidget {
  const RegistrationConfirmationScreen({super.key});

  @override
  State<RegistrationConfirmationScreen> createState() => _RegistrationConfirmationScreenState();
}

class _RegistrationConfirmationScreenState extends State<RegistrationConfirmationScreen> {
  late ConfettiController _confetti;
  Registration? _registration;
  EventItem? _event;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 800));
    WidgetsBinding.instance.addPostFrameCallback((_) => _confetti.play());

    final params = Get.find<NavigationController>().screenParams;
    final regId = params['registrationId'];
    final eventId = params['eventId'];
    if (regId != null) {
      DataService.instance.getRegistrationById(regId).then((r) {
        if (mounted) setState(() => _registration = r);
      });
    }
    if (eventId != null) {
      DataService.instance.getEventById(eventId).then((e) {
        if (mounted) setState(() => _event = e);
      });
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final params = nav.screenParams;

    return Container(
      color: AppColors.screenBg,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.forest, boxShadow: [BoxShadow(color: AppColors.emerald950.withValues(alpha: 0.2), blurRadius: 24, offset: const Offset(0, 8))]),
                            alignment: Alignment.center,
                            child: const Icon(LucideIcons.checkCircle2, size: 42, color: AppColors.emerald300),
                          ).animate().scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 450.ms, curve: Curves.elasticOut),
                          const SizedBox(height: 22),
                          Text("You're in.", style: AppText.display(size: 28, weight: FontWeight.w700, color: AppColors.stone900)).animate(delay: 180.ms).fadeIn(duration: 300.ms),
                          const SizedBox(height: 6),
                          Text('Your registration has been confirmed and added to your wallet.', textAlign: TextAlign.center, style: AppText.body(size: 12, color: AppColors.stone600, height: 1.4)).animate(delay: 260.ms).fadeIn(duration: 300.ms),
                          if (_event != null) ...[
                            const SizedBox(height: 22),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(_event!.imageUrl, width: 64, height: 64, fit: BoxFit.cover)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(6)), child: Text(_event!.category.toUpperCase(), style: AppText.body(size: 8.5, weight: FontWeight.w800, color: AppColors.emerald800))),
                                        const SizedBox(height: 4),
                                        Text(_event!.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 13, weight: FontWeight.w700, color: AppColors.stone900)),
                                        Text('${_event!.date} · ${_event!.time}', style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.stone500)),
                                      ]),
                                    ),
                                  ]),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.only(top: 10),
                                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.stone100))),
                                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                      Row(children: [const Icon(LucideIcons.mapPin, size: 13, color: AppColors.stone400), const SizedBox(width: 5), Expanded(child: Text(_event!.venueName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: AppColors.stone600)))]),
                                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(8)), child: Text(_registration?.ticketCode ?? 'CONFIRMED', style: AppText.body(size: 10.5, weight: FontWeight.w800, color: AppColors.forest))),
                                    ]),
                                  ),
                                ],
                              ),
                            ).animate(delay: 350.ms).fadeIn(duration: 300.ms).slideY(begin: 0.08, end: 0),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Column(children: [
                    AppButton.primary(
                      label: 'View QR Pass',
                      icon: LucideIcons.ticket,
                      size: AppButtonSize.lg,
                      fullWidth: true,
                      onPressed: () => nav.navigate(AppScreen.qrPass, {'registrationId': _registration?.id ?? params['registrationId'] ?? ''}),
                    ),
                    const SizedBox(height: 10),
                    AppButton.secondary(label: 'Go to My Events', size: AppButtonSize.lg, fullWidth: true, onPressed: () => nav.setActiveTab('my-events')),
                  ]),
                ],
              ),
            ),
          ),
          Positioned(
            top: -10,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirection: -pi / 2,
              numberOfParticles: 24,
              gravity: 0.25,
              emissionFrequency: 1,
              maxBlastForce: 22,
              minBlastForce: 10,
              colors: const [AppColors.forest, AppColors.forestLight, AppColors.gold, AppColors.cream],
            ),
          ),
        ],
      ),
    );
  }
}
