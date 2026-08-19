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
import '../../widgets/form_field.dart';
import '../../widgets/user_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _applying = false;
  final _reasonCtrl = TextEditingController();

  Future<void> _handleApply() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    if (user == null) return;
    setState(() => _applying = true);
    try {
      await DataService.instance.requestOrganizerRole(user.id);
      auth.updateCurrentUser((u) => u.copyWith(isPendingOrganizer: true));
      if (mounted) Navigator.of(context).maybePop();
      Get.find<ToastController>().success('Application Submitted', 'Your organizer request is now in the Admin Approval queue.');
    } catch (err) {
      Get.find<ToastController>().error('Application Error', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  void _showOrganizerModal() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheetState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(16)), alignment: Alignment.center, child: const Icon(LucideIcons.briefcase, size: 18, color: AppColors.amber300)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Organizer Application', style: AppText.display(size: 14.5, weight: FontWeight.w700, color: AppColors.stone900)),
                      Text('Tell us about your upcoming gatherings', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                AppFormField(
                  label: 'Why would you like to host events?',
                  helper: 'Briefly mention your organization, event format, or topic.',
                  required: true,
                  child: AppTextarea(controller: _reasonCtrl, minLines: 3, placeholder: 'e.g., We host monthly design and AI roundtables with 50+ members...', enabled: !_applying),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: AppButton.secondary(label: 'Cancel', onPressed: _applying ? null : () => Navigator.of(ctx).maybePop())),
                  const SizedBox(width: 10),
                  Expanded(child: AppButton.primary(label: 'Submit Application', icon: LucideIcons.send, loading: _applying, onPressed: _handleApply)),
                ]),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();
    final user = auth.currentUser.value;
    if (user == null) return const SizedBox.shrink();

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.forestDark, AppColors.forest],
                ),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  UserAvatar(url: user.avatarUrl, size: 64, background: AppColors.forestLight, iconColor: AppColors.stone300),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: user.role == UserRole.admin ? AppColors.purple600 : (user.role == UserRole.organizer ? AppColors.amber500 : AppColors.emerald500), border: Border.all(color: AppColors.forest, width: 2)),
                    ),
                  ),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(child: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(size: 17, weight: FontWeight.w700, color: AppColors.cream))),
                        const SizedBox(width: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)), child: Text(user.isGuest ? 'guest' : user.role.label, style: AppText.body(size: 9.5, weight: FontWeight.w700, color: AppColors.emerald200))),
                      ]),
                      const SizedBox(height: 3),
                      Text(user.isGuest ? 'Not signed in' : user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 11.5, color: AppColors.stone300)),
                      if (!user.isGuest && user.phone != null && user.phone!.isNotEmpty) Text(user.phone!, style: AppText.body(size: 10.5, color: AppColors.stone400)),
                    ],
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  if (user.isGuest)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [const Icon(LucideIcons.compass, size: 14, color: AppColors.amber400), const SizedBox(width: 6), Flexible(child: Text("You're Browsing as a Guest", style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.cream)))]),
                          const SizedBox(height: 3),
                          Text('Create a free account to register for events, save favorites, and leave feedback.', style: AppText.body(size: 10.5, color: AppColors.stone300, height: 1.4)),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: AppButton.primary(label: 'Create Account', size: AppButtonSize.sm, onPressed: () {
                              nav.resetToAuth(AppScreen.register);
                              auth.endGuestSession();
                            })),
                            const SizedBox(width: 8),
                            Expanded(child: AppButton.secondary(label: 'Login', size: AppButtonSize.sm, onPressed: () {
                              nav.resetToAuth(AppScreen.login);
                              auth.endGuestSession();
                            })),
                          ]),
                        ],
                      ),
                    )
                  else if (user.role == UserRole.attendee)
                    user.isPendingOrganizer
                        ? Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: AppColors.amber50, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFFCD34D))),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0xFFFDE68A).withValues(alpha: 0.8), borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: const Icon(LucideIcons.clock, size: 17, color: AppColors.amber900)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Organizer Application Pending', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.amber950)),
                                  const SizedBox(height: 3),
                                  Text('Our platform administrators are currently reviewing your hosting credentials.', style: AppText.body(size: 11, color: AppColors.amber800, height: 1.4)),
                                ]),
                              ),
                            ]),
                          )
                        : Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(24)),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [const Icon(LucideIcons.calendarPlus, size: 14, color: AppColors.amber400), const SizedBox(width: 6), Flexible(child: Text('Host Your Own Events', style: AppText.display(size: 12.5, weight: FontWeight.w700, color: AppColors.cream)))]),
                                  const SizedBox(height: 3),
                                  Text('Upgrade your account to create, manage, and scan ticket passes.', style: AppText.body(size: 10.5, color: AppColors.stone300)),
                                ]),
                              ),
                              const SizedBox(width: 10),
                              InkWell(
                                onTap: _showOrganizerModal,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppColors.emerald500, borderRadius: BorderRadius.circular(12)), child: Text('Apply Now', style: AppText.body(size: 11, weight: FontWeight.w800, color: AppColors.stone950))),
                              ),
                            ]),
                          ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  if (!user.isGuest) ...[
                    _sectionCard('Account & Security', [
                      _row(LucideIcons.user, 'Personal Information', 'Name, email, and contact details', () => nav.navigate(AppScreen.editProfile)),
                      _row(LucideIcons.keyRound, 'Password & Security', 'Update your access credentials', () => nav.navigate(AppScreen.changePassword)),
                      _row(LucideIcons.bell, 'Notifications & Alerts', 'Push, email, and event reminder alerts', () => nav.navigate(AppScreen.notificationPreferences)),
                    ]),
                    const SizedBox(height: 14),
                  ],
                  _sectionCard('Support & Platform', [
                    _row(LucideIcons.info, 'About EventEase', 'Platform mission and version info', () => nav.navigate(AppScreen.about)),
                    _row(LucideIcons.mail, 'Contact Support', 'Send an inquiry directly to administration', () => nav.navigate(AppScreen.contactUs)),
                  ]),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => user.isGuest
                        ? auth.logout()
                        : ConfirmDialog.show(
                            context,
                            variant: ConfirmVariant.danger,
                            title: 'Sign Out?',
                            description: 'Are you sure you want to end your current EventEase session?',
                            confirmText: 'Sign Out',
                            cancelText: 'Cancel',
                            onConfirm: () async => auth.logout(),
                          ),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                        const Icon(LucideIcons.logOut, size: 15, color: AppColors.rose700),
                        const SizedBox(width: 8),
                        Text(user.isGuest ? 'Exit Guest Mode' : 'Sign Out of EventEase', style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.rose700)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), child: Text(title.toUpperCase(), style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.stone400, letterSpacing: 0.5))),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.stone100, borderRadius: BorderRadius.circular(11)), alignment: Alignment.center, child: Icon(icon, size: 15, color: AppColors.forest)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                Text(subtitle, style: AppText.body(size: 10.5, color: AppColors.stone500)),
              ]),
            ),
            const Icon(LucideIcons.chevronRight, size: 15, color: AppColors.stone400),
          ],
        ),
      ),
    );
  }
}
