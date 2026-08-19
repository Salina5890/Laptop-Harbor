import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../data/models/models.dart';
import 'status_badge.dart';


class QRPass extends StatelessWidget {
  final Registration registration;

  const QRPass({super.key, required this.registration});

  @override
  Widget build(BuildContext context) {
    final isAttended = registration.status == RegistrationStatus.attended;
    String dateFormatted = registration.eventDate;
    try {
      dateFormatted = DateFormat('EEE, MMM d, yyyy').format(DateTime.parse(registration.eventDate));
    } catch (_) {}

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.forest,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.forestLight),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.emerald950.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.emerald800.withValues(alpha: 0.6)),
                          ),
                          child: Text(
                            registration.eventCategory.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(size: 10.5, weight: FontWeight.w800, color: AppColors.emerald300, letterSpacing: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: registration.status.label),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    registration.eventTitle,
                    style: AppText.display(size: 19, weight: FontWeight.w700, color: AppColors.cream, height: 1.2),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    const Icon(LucideIcons.calendar, size: 15, color: AppColors.emerald300),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$dateFormatted · ${registration.eventTime}', style: AppText.body(size: 12, color: AppColors.stone200))),
                  ]),
                  const SizedBox(height: 7),
                  Row(children: [
                    const Icon(LucideIcons.mapPin, size: 15, color: AppColors.emerald300),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${registration.eventVenueName}, ${registration.eventLocation}',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, color: AppColors.stone200)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.only(top: 11),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x99234D3B)))),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ATTENDEE', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald300.withValues(alpha: 0.8), letterSpacing: 0.6)),
                              const SizedBox(height: 2),
                              Text(registration.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone100)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('TICKET CODE', style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald300.withValues(alpha: 0.8), letterSpacing: 0.6)),
                              const SizedBox(height: 2),
                              Text(registration.ticketCode, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.emerald200)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
              child: CustomPaint(painter: _DashedLinePainter(), size: const Size(double.infinity, 20)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 6)),
                    ]),
                    child: SizedBox(
                      width: 176,
                      height: 176,
                      child: QrImageView(
                        data: registration.qrCode,
                        version: QrVersions.auto,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                        size: 176,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.forest),
                        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.forest),
                      ),
                    ),
                  ).animate().scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 400.ms, delay: 180.ms),
                  const SizedBox(height: 10),
                  Text(
                    registration.qrCode,
                    textAlign: TextAlign.center,
                    style: AppText.body(size: 9, weight: FontWeight.w700, color: AppColors.stone500, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 10),
                  isAttended
                      ? Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                          const Icon(LucideIcons.checkCircle2, size: 15, color: AppColors.teal300),
                          const SizedBox(width: 6),
                          Text('Entry Verified & Attended', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.teal300)),
                        ])
                      : Text('Show this pass at venue door for express check-in',
                          textAlign: TextAlign.center, style: AppText.body(size: 12, weight: FontWeight.w500, color: AppColors.stone300)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x99234D3B)
      ..strokeWidth = 2;
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    double x = 0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
