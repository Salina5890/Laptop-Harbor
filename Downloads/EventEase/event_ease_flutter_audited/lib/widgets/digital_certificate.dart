import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../data/models/models.dart';
import '../state/toast_controller.dart';
import 'buttons.dart';
import 'logo_mark.dart';

class DigitalCertificate extends StatefulWidget {
  final Registration registration;
  final VoidCallback onBack;

  const DigitalCertificate({super.key, required this.registration, required this.onBack});

  @override
  State<DigitalCertificate> createState() => _DigitalCertificateState();
}

class _DigitalCertificateState extends State<DigitalCertificate> {
  bool _downloaded = false;

  void _handleDownload() {
    setState(() => _downloaded = true);
    Get.find<ToastController>().success('Certificate Downloaded', 'Saved digital credential to your device.');
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _downloaded = false);
    });
  }

  void _handleShare() {
    Get.find<ToastController>().success('Link Copied', 'Certificate verification link copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.registration;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: widget.onBack,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone600),
                    const SizedBox(width: 5),
                    Text('Back to My Events', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone600)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.emerald100.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(999), border: Border.all(color: const Color(0xFF6EE7B7))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(LucideIcons.shieldCheck, size: 13, color: AppColors.emerald700),
                    const SizedBox(width: 5),
                    Text('Verified Credential', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald800)),
                  ]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 460),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.creamCard,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.forest.withValues(alpha: 0.3), width: 4),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.03,
                      child: Center(child: LogoMark(size: LogoSize.xl)),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(16)),
                          alignment: Alignment.center,
                          child: const Icon(LucideIcons.award, size: 26, color: AppColors.amber300),
                        ),
                        const SizedBox(height: 10),
                        Text('CERTIFICATE OF ATTENDANCE',
                            style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.forest, letterSpacing: 2.5)),
                        const SizedBox(height: 2),
                        Text('EventEase Verified Credential', style: AppText.body(size: 11, color: AppColors.stone500)),
                      ]),
                      const SizedBox(height: 18),
                      Column(children: [
                        Text('This is proudly presented to', style: AppText.body(size: 11.5, color: AppColors.stone600, height: 1.3)),
                        const SizedBox(height: 6),
                        Text(reg.userName,
                            textAlign: TextAlign.center,
                            style: AppText.display(size: 24, weight: FontWeight.w700, color: AppColors.forest)),
                        const SizedBox(height: 8),
                        Text('for verified participation and active engagement in',
                            textAlign: TextAlign.center, style: AppText.body(size: 11.5, color: AppColors.stone600, height: 1.3)),
                        const SizedBox(height: 6),
                        Text(reg.eventTitle,
                            textAlign: TextAlign.center,
                            style: AppText.display(size: 16, weight: FontWeight.w700, color: AppColors.stone900)),
                        const SizedBox(height: 4),
                        Text('Conducted on ${reg.eventDate} · ${reg.eventVenueName}',
                            textAlign: TextAlign.center, style: AppText.body(size: 10.5, color: AppColors.stone500)),
                      ]),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.only(top: 14),
                        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xCCD6D3D1)))),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('EventEase Executive', style: AppText.display(size: 11.5, weight: FontWeight.w700, color: AppColors.forest)),
                              Text('CREDENTIAL AUTHORITY', style: AppText.body(size: 8.5, weight: FontWeight.w700, color: AppColors.stone500, letterSpacing: 0.6)),
                            ]),
                            Container(
                              width: 54,
                              height: 54,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(colors: [Color(0xFFB45309), Color(0xFFFBBF24), Color(0xFFFEF08A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              ),
                              child: Container(
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.creamCard),
                                alignment: Alignment.center,
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  Text('OFFICIAL', style: AppText.body(size: 7, weight: FontWeight.w800, color: AppColors.amber800)),
                                  Text(reg.ticketCode.length >= 4 ? reg.ticketCode.substring(reg.ticketCode.length - 4) : reg.ticketCode,
                                      style: AppText.body(size: 7, color: AppColors.stone600)),
                                ]),
                              ),
                            ),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(reg.ticketCode, style: AppText.body(size: 10, weight: FontWeight.w700, color: AppColors.stone800)),
                              Text('ID HASH', style: AppText.body(size: 8.5, weight: FontWeight.w700, color: AppColors.stone500, letterSpacing: 0.6)),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: AppButton.primary(
                  label: _downloaded ? 'Downloaded' : 'Download Certificate',
                  icon: _downloaded ? LucideIcons.check : LucideIcons.download,
                  onPressed: _handleDownload,
                ),
              ),
              const SizedBox(width: 10),
              AppButton.secondary(label: 'Share', icon: LucideIcons.share2, onPressed: _handleShare),
            ]),
          ],
        ),
      ),
    );
  }
}
