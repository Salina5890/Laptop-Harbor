import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/qr_pass.dart';

class QRPassScreen extends StatefulWidget {
  const QRPassScreen({super.key});

  @override
  State<QRPassScreen> createState() => _QRPassScreenState();
}

class _QRPassScreenState extends State<QRPassScreen> {
  Registration? _registration;
  bool _loading = true;
  bool _busy = false;
  final _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    final id = Get.find<NavigationController>().screenParams['registrationId'];
    if (id != null) {
      DataService.instance.getRegistrationById(id).then((reg) {
        if (!mounted) return;
        setState(() {
          _registration = reg;
          _loading = false;
        });
      });
    } else {
      _loading = false;
    }
  }

  Future<Uint8List?> _capturePng() async {
    try {
      return await _screenshotController.capture(pixelRatio: 3, delay: const Duration(milliseconds: 20));
    } catch (_) {
      return null;
    }
  }

  String _safeFileSlug(Registration reg) => reg.ticketCode.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');

  Future<void> _handleShare() async {
    final reg = _registration;
    if (reg == null || _busy) return;
    setState(() => _busy = true);
    try {
      final png = await _capturePng();
      if (png == null) throw Exception('Could not capture the pass image.');
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(png, name: 'eventease-pass-${_safeFileSlug(reg)}.png', mimeType: 'image/png')],
          subject: 'My EventEase Ticket',
          text: 'My pass for "${reg.eventTitle}" on ${reg.eventDate} — ticket ${reg.ticketCode}.',
        ),
      );
    } catch (err) {
      Get.find<ToastController>().error('Share Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _downloadJpg() async {
    final reg = _registration;
    if (reg == null || _busy) return;
    setState(() => _busy = true);
    try {
      final png = await _capturePng();
      if (png == null) throw Exception('Could not capture the pass image.');
      final decoded = img.decodePng(png);
      if (decoded == null) throw Exception('Could not process the pass image.');
      final jpgBytes = img.encodeJpg(decoded, quality: 92);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(jpgBytes, name: 'eventease-pass-${_safeFileSlug(reg)}.jpg', mimeType: 'image/jpeg')],
          subject: 'My EventEase Ticket (JPG)',
        ),
      );
      Get.find<ToastController>().success('Pass Ready', 'Your JPG pass is ready to save.');
    } catch (err) {
      Get.find<ToastController>().error('Download Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _downloadPdf() async {
    final reg = _registration;
    if (reg == null || _busy) return;
    setState(() => _busy = true);
    try {
      final png = await _capturePng();
      if (png == null) throw Exception('Could not capture the pass image.');
      final doc = pw.Document();
      final image = pw.MemoryImage(png);
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (ctx) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
      final pdfBytes = await doc.save();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(pdfBytes, name: 'eventease-pass-${_safeFileSlug(reg)}.pdf', mimeType: 'application/pdf')],
          subject: 'My EventEase Ticket (PDF)',
        ),
      );
      Get.find<ToastController>().success('Pass Ready', 'Your PDF pass is ready to save.');
    } catch (err) {
      Get.find<ToastController>().error('Download Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showDownloadOptions() {
    if (_busy) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.of(ctx).padding.bottom),
        decoration: const BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: AppColors.stone300, borderRadius: BorderRadius.circular(999)))),
            Text('Download Pass', style: AppText.display(size: 15.5, weight: FontWeight.w700, color: AppColors.stone900)),
            const SizedBox(height: 4),
            Text('Choose a format to save your ticket.', style: AppText.body(size: 11.5, color: AppColors.stone500)),
            const SizedBox(height: 14),
            _downloadOptionRow(
              icon: LucideIcons.image,
              title: 'Save as JPG',
              subtitle: 'Ticket image — quick to save and share',
              onTap: () {
                Navigator.of(ctx).maybePop();
                _downloadJpg();
              },
            ),
            const SizedBox(height: 8),
            _downloadOptionRow(
              icon: LucideIcons.fileText,
              title: 'Save as PDF',
              subtitle: 'Print-friendly document',
              onTap: () {
                Navigator.of(ctx).maybePop();
                _downloadPdf();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _downloadOptionRow({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.stone200)),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: Icon(icon, size: 18, color: AppColors.amber300)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.body(size: 12.5, weight: FontWeight.w700, color: AppColors.stone900)),
              Text(subtitle, style: AppText.body(size: 10.5, color: AppColors.stone500)),
            ]),
          ),
          const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.stone400),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final reg = _registration;
    if (reg == null) {
      return Container(
        color: AppColors.screenBg,
        alignment: Alignment.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Pass not found.', style: AppText.body(size: 13, weight: FontWeight.w700, color: AppColors.stone800)),
          const SizedBox(height: 12),
          AppButton.primary(label: 'Go Back', onPressed: nav.goBack),
        ]),
      );
    }

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 40),
        child: Column(
          children: [
            Row(children: [
              InkWell(onTap: nav.goBack, child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone700), const SizedBox(width: 5), Text('Back', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone700))])),
            ]),
            const SizedBox(height: 12),
            Screenshot(controller: _screenshotController, child: QRPass(registration: reg)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: AppButton.primary(label: 'Download', icon: LucideIcons.download, loading: _busy, onPressed: _showDownloadOptions)),
              const SizedBox(width: 10),
              Expanded(child: AppButton.secondary(label: 'Share', icon: LucideIcons.share2, loading: _busy, onPressed: _handleShare)),
            ]),
          ],
        ),
      ),
    );
  }
}
