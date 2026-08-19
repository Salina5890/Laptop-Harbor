import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';

class AttendanceScannerScreen extends StatefulWidget {
  const AttendanceScannerScreen({super.key});

  @override
  State<AttendanceScannerScreen> createState() => _AttendanceScannerScreenState();
}

class _AttendanceScannerScreenState extends State<AttendanceScannerScreen> {
  List<EventItem> _events = [];
  String _selectedEventId = 'all';
  final _codeCtrl = TextEditingController();
  bool _processing = false;
  Registration? _lastScanned;
  String _scanStatus = 'idle';
  String _scanError = '';
  List<Registration> _demoAttendees = [];

  @override
  void initState() {
    super.initState();
    final param = Get.find<NavigationController>().screenParams['eventId'];
    if (param != null) _selectedEventId = param;
    _loadEvents();
    _loadDemo();
  }

  Future<void> _loadEvents() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final evts = await DataService.instance.getEventsByOrganizer(user.id);
    if (!mounted) return;
    setState(() {
      _events = evts;
      if (Get.find<NavigationController>().screenParams['eventId'] == null && evts.isNotEmpty && _selectedEventId == 'all') {
        _selectedEventId = evts.first.id;
      }
    });
  }

  Future<void> _loadDemo() async {
    final regs = await DataService.instance.getAllRegistrations();
    if (!mounted) return;
    setState(() => _demoAttendees = regs.where((r) => r.status == RegistrationStatus.confirmed).take(4).toList());
  }

  Future<void> _submitScan(String code) async {
    if (code.trim().isEmpty) {
      Get.find<ToastController>().error('Input Required', 'Please enter a ticket or QR pass code.');
      return;
    }
    setState(() {
      _processing = true;
      _scanStatus = 'idle';
      _scanError = '';
    });
    try {
      final reg = await DataService.instance.checkIn(code.trim());
      setState(() {
        _lastScanned = reg;
        _scanStatus = 'success';
        _codeCtrl.clear();
      });
      Get.find<ToastController>().success('Pass Verified & Admitted', '${reg.userName} successfully checked in.');
      await _loadDemo();
      // Briefly show the "Pass Verified" confirmation, then jump to the
      // Attendance / Participants roster so the organizer sees the updated
      // check-in list without an extra tap.
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      Get.find<NavigationController>().setActiveTab('participants');
    } catch (err) {
      final msg = err.toString().replaceFirst('Exception: ', '');
      setState(() {
        _scanStatus = 'error';
        _scanError = msg;
      });
      Get.find<ToastController>().error('Check-in Denied', msg);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _openCameraScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.stone900,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Scan QR Pass with Camera', style: AppText.display(size: 15, weight: FontWeight.w700, color: Colors.white)),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      final String? code = barcode.rawValue;
                      if (code != null && code.isNotEmpty) {
                        Navigator.of(ctx).pop();
                        _submitScan(code);
                        break;
                      }
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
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
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ORGANIZER CHECK-IN', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald300, letterSpacing: 0.5)),
                      const SizedBox(height: 3),
                      Text('Attendance Scanner', style: AppText.display(size: 21, weight: FontWeight.w700, color: AppColors.cream)),
                    ]),
                    InkWell(
                      onTap: () => nav.setActiveTab('participants'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.users, size: 13, color: AppColors.emerald200), const SizedBox(width: 5), Text('View Roster', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: AppColors.emerald200))])),
                    ),
                  ]),
                  if (_events.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: AppColors.emerald950.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.emerald800.withValues(alpha: 0.6))),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedEventId,
                          isExpanded: true,
                          dropdownColor: AppColors.forestDark,
                          icon: const Icon(LucideIcons.chevronDown, size: 14, color: Colors.white70),
                          style: AppText.body(size: 11.5, weight: FontWeight.w600, color: Colors.white),
                          items: [
                            const DropdownMenuItem(value: 'all', child: Text('All Hosted Events')),
                            for (final e in _events) DropdownMenuItem(value: e.id, child: Text('${e.title} (${e.registeredCount}/${e.capacity})', overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) => setState(() => _selectedEventId = v ?? 'all'),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 220),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: AppColors.stone900, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone800)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _openCameraScanner,
                          child: Container(
                            width: 176,
                            height: 176,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.emerald400.withValues(alpha: 0.8), width: 2, style: BorderStyle.solid)),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.qrCode, size: 64, color: AppColors.emerald400.withValues(alpha: 0.8)),
                                const SizedBox(height: 8),
                                Text('TAP TO SCAN', style: AppText.body(size: 10, weight: FontWeight.w800, color: AppColors.emerald300)),
                              ],
                            ),
                          ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 1400.ms, begin: 1, curve: Curves.easeInOut),
                        ),
                        const SizedBox(height: 16),
                        AppButton.primary(
                          label: 'Open Camera Scanner 📷',
                          icon: LucideIcons.camera,
                          onPressed: _openCameraScanner,
                        ),
                        const SizedBox(height: 8),
                        Text('Point camera at attendee QR Pass or type ticket code below', textAlign: TextAlign.center, style: AppText.body(size: 11, color: AppColors.stone400)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_scanStatus == 'success' && _lastScanned != null)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF6EE7B7))),
                      child: Row(children: [
                        Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.emerald600, borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: const Icon(LucideIcons.check, size: 19, color: Colors.white)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('PASS VERIFIED', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.emerald800)), Text(_lastScanned!.ticketCode, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.stone600))]),
                            Text(_lastScanned!.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 13, weight: FontWeight.w700, color: AppColors.stone900)),
                            Text(_lastScanned!.eventTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 10.5, color: AppColors.stone600)),
                          ]),
                        ),
                      ]),
                    ).animate().fadeIn(duration: 250.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
                  if (_scanStatus == 'error')
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: AppColors.rose50, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFFDA4AF))),
                      child: Row(children: [
                        Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.rose600, borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: const Icon(LucideIcons.x, size: 19, color: Colors.white)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('CHECK-IN DENIED', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.rose800)),
                            Text(_scanError, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.rose950)),
                          ]),
                        ),
                      ]),
                    ).animate().fadeIn(duration: 250.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
                  if (_scanStatus != 'idle') const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Manual Ticket / QR Verification', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.stone800)),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: Container(
                              height: 40,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(color: AppColors.stone50, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.stone200)),
                              child: TextField(controller: _codeCtrl, style: AppText.body(size: 11.5, weight: FontWeight.w700), decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'e.g. EE-TKT-1042 or EE-PASS-...', hintStyle: AppText.body(size: 11.5, color: AppColors.stone400))),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppButton.primary(label: 'Verify', size: AppButtonSize.sm, loading: _processing, onPressed: () => _submitScan(_codeCtrl.text)),
                        ]),
                      ],
                    ),
                  ),
                  if (_demoAttendees.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Quick Test: Tap to Simulate Scan', style: AppText.display(size: 12, weight: FontWeight.w700, color: AppColors.stone800)), Text('Confirmed Attendees', style: AppText.body(size: 9.5, color: AppColors.stone400))]),
                          const SizedBox(height: 10),
                          for (final att in _demoAttendees)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: AppColors.stone50, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
                                child: Row(children: [
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(att.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.stone900)), Text(att.ticketCode, style: AppText.body(size: 10, color: AppColors.stone500))])),
                                  InkWell(
                                    onTap: _processing ? null : () => _submitScan(att.ticketCode),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(10)), child: Text('Simulate Scan', style: AppText.body(size: 10.5, weight: FontWeight.w700, color: Colors.white))),
                                  ),
                                ]),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
