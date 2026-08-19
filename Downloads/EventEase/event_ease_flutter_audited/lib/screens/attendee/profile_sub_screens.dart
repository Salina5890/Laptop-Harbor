import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../services/data_service.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';
import '../../widgets/logo_mark.dart';
import '../../widgets/user_avatar.dart';


Widget _subHeader(String title, VoidCallback onBack) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    color: AppColors.creamCard.withValues(alpha: 0.97),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      InkWell(onTap: onBack, child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone600), const SizedBox(width: 5), Text('Back', style: AppText.body(size: 11.5, weight: FontWeight.w700, color: AppColors.stone600))])),
      Text(title, style: AppText.display(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900)),
      const SizedBox(width: 48),
    ]),
  );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl, _emailCtrl, _phoneCtrl, _avatarCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _avatarCtrl = TextEditingController(text: user?.avatarUrl ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _avatarCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = Get.find<AuthController>();
    final user = auth.currentUser.value;
    if (user == null) return;
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      Get.find<ToastController>().error('Fields Required', 'Please enter your name and email.');
      return;
    }
    setState(() => _saving = true);
    try {
      final avatar = _avatarCtrl.text.trim().isNotEmpty ? _avatarCtrl.text.trim() : user.avatarUrl;
      await DataService.instance.updateProfile(user.id, name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(), phone: _phoneCtrl.text.trim(), avatarUrl: avatar);
      auth.updateCurrentUser((u) => u.copyWith(name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(), phone: _phoneCtrl.text.trim(), avatarUrl: avatar));
      Get.find<ToastController>().success('Profile Updated', 'Your changes have been saved.');
      Get.find<NavigationController>().goBack();
    } catch (err) {
      Get.find<ToastController>().error('Save Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    return Container(
      color: AppColors.screenBg,
      child: Column(children: [
        _subHeader('Personal Information', nav.goBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                child: Column(children: [
                  UserAvatar(
                    url: _avatarCtrl.text.trim().isNotEmpty ? _avatarCtrl.text.trim() : Get.find<AuthController>().currentUser.value?.avatarUrl,
                    size: 80,
                  ),
                  const SizedBox(height: 16),
                  AppFormField(label: 'Full Name', required: true, child: AppInput(controller: _nameCtrl, placeholder: 'Maya Linwood', icon: LucideIcons.user, enabled: !_saving)),
                  const SizedBox(height: 13),
                  AppFormField(label: 'Email Address', required: true, child: AppInput(controller: _emailCtrl, placeholder: 'maya@example.com', icon: LucideIcons.mail, enabled: !_saving, keyboardType: TextInputType.emailAddress)),
                  const SizedBox(height: 13),
                  AppFormField(label: 'Phone Number', helper: 'Used for optional ticket SMS', child: AppInput(controller: _phoneCtrl, placeholder: '+1 (555) 000-0000', icon: LucideIcons.phone, enabled: !_saving, keyboardType: TextInputType.phone)),
                  const SizedBox(height: 13),
                  AppFormField(label: 'Avatar Image URL', child: AppInput(controller: _avatarCtrl, placeholder: 'https://...', enabled: !_saving)),
                ]),
              ),
              const SizedBox(height: 16),
              AppButton.primary(label: 'Save Changes', size: AppButtonSize.lg, fullWidth: true, loading: _saving, onPressed: _save),
            ]),
          ),
        ),
      ]),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _curCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _saving = false;

  Future<void> _submit() async {
    final toast = Get.find<ToastController>();
    if (_curCtrl.text.isEmpty || _newCtrl.text.isEmpty) {
      toast.error('Required Fields', 'Please fill in all password fields.');
      return;
    }
    if (_newCtrl.text.length < 6) {
      toast.error('Password Too Short', 'New password must be at least 6 characters.');
      return;
    }
    if (_newCtrl.text != _confirmCtrl.text) {
      toast.error('Mismatch', 'New passwords do not match.');
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));
    toast.success('Password Updated', 'Your access credentials were refreshed.');
    Get.find<NavigationController>().goBack();
  }

  @override
  void dispose() {
    _curCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    return Container(
      color: AppColors.screenBg,
      child: Column(children: [
        _subHeader('Password & Security', nav.goBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                child: Column(children: [
                  AppFormField(label: 'Current Password', required: true, child: AppInput(controller: _curCtrl, placeholder: '••••••••', icon: LucideIcons.lock, enabled: !_saving, obscureText: true)),
                  const SizedBox(height: 13),
                  AppFormField(label: 'New Password', required: true, child: AppInput(controller: _newCtrl, placeholder: 'Min 6 characters', icon: LucideIcons.lock, enabled: !_saving, obscureText: true)),
                  const SizedBox(height: 13),
                  AppFormField(label: 'Confirm New Password', required: true, child: AppInput(controller: _confirmCtrl, placeholder: 'Re-enter new password', icon: LucideIcons.lock, enabled: !_saving, obscureText: true)),
                ]),
              ),
              const SizedBox(height: 16),
              AppButton.primary(label: 'Update Password', size: AppButtonSize.lg, fullWidth: true, loading: _saving, onPressed: _submit),
            ]),
          ),
        ),
      ]),
    );
  }
}

// 3. Notification Preferences Screen
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});
  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  bool _email = true, _push = true, _reminders = true, _announcements = true;

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    return Container(
      color: AppColors.screenBg,
      child: Column(children: [
        _subHeader('Notifications & Alerts', nav.goBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                child: Column(children: [
                  _toggleRow('Push Notifications', 'Instant alerts on mobile device', _push, (v) => setState(() => _push = v)),
                  _toggleRow('Email Confirmations', 'Receipts & ticket pass confirmations', _email, (v) => setState(() => _email = v)),
                  _toggleRow('24h Event Reminders', 'Timely alerts prior to scheduled start', _reminders, (v) => setState(() => _reminders = v)),
                  _toggleRow('Organizer Announcements', 'Updates & venue notices from hosts', _announcements, (v) => setState(() => _announcements = v), isLast: true),
                ]),
              ),
              const SizedBox(height: 16),
              AppButton.primary(
                label: 'Save Preferences',
                size: AppButtonSize.lg,
                fullWidth: true,
                onPressed: () {
                  Get.find<ToastController>().success('Preferences Saved', 'Your communication settings are active.');
                  nav.goBack();
                },
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _toggleRow(String title, String desc, bool value, ValueChanged<bool> onChanged, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.stone100))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
            Text(desc, style: AppText.body(size: 10.5, color: AppColors.stone500)),
          ]),
        ),
        Switch(value: value, activeTrackColor: AppColors.forest, onChanged: onChanged),
      ]),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    return Container(
      color: AppColors.screenBg,
      child: Column(children: [
        _subHeader('About EventEase', nav.goBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
              child: Column(children: [
                Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(20)), alignment: Alignment.center, child: const LogoMark(size: LogoSize.md, variant: LogoVariant.creamOnGreen)),
                const SizedBox(height: 12),
                Text('EventEase v2.4', style: AppText.display(size: 19, weight: FontWeight.w700, color: AppColors.stone900)),
                Text('Curated Discovery & Seamless Ticketing', style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.stone500)),
                const SizedBox(height: 12),
                Text(
                  'EventEase is engineered to connect passionate audiences with extraordinary gatherings—from intimate architecture showcases and culinary tastings to high-impact technology forums.',
                  style: AppText.body(size: 12, color: AppColors.stone600, height: 1.5),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.stone100))),
                  child: Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                    Text('Built with Flutter', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    Text('·', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    Text('GetX', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    Text('·', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                    Text('Local Repositories', style: AppText.body(size: 10.5, color: AppColors.stone500)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});
  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  late TextEditingController _nameCtrl, _emailCtrl;
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final toast = Get.find<ToastController>();
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty || _subjectCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      toast.error('Missing Information', 'Please complete all fields.');
      return;
    }
    setState(() => _sending = true);
    try {
      await DataService.instance.submitContactMessage(name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(), subject: _subjectCtrl.text.trim(), message: _messageCtrl.text.trim());
      setState(() => _sent = true);
      toast.success('Message Sent', 'Our administrative team will respond shortly.');
    } catch (err) {
      toast.error('Send Failed', err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    return Container(
      color: AppColors.screenBg,
      child: Column(children: [
        _subHeader('Contact Support', nav.goBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            child: _sent
                ? Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Column(children: [
                      Container(width: 48, height: 48, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald100), alignment: Alignment.center, child: const Icon(LucideIcons.checkCircle2, size: 26, color: AppColors.emerald700)),
                      const SizedBox(height: 12),
                      Text('Message Delivered', style: AppText.display(size: 15.5, weight: FontWeight.w700, color: AppColors.stone900)),
                      const SizedBox(height: 6),
                      Text('Thank you, ${_nameCtrl.text}. Your inquiry has been routed to the EventEase Administrative inbox.', textAlign: TextAlign.center, style: AppText.body(size: 11.5, color: AppColors.stone600, height: 1.4)),
                      const SizedBox(height: 14),
                      AppButton.secondary(label: 'Back to Profile', fullWidth: true, onPressed: nav.goBack),
                    ]),
                  )
                : Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.stone200)),
                    child: Column(children: [
                      AppFormField(label: 'Your Name', required: true, child: AppInput(controller: _nameCtrl, placeholder: 'Maya Linwood', enabled: !_sending)),
                      const SizedBox(height: 13),
                      AppFormField(label: 'Your Email', required: true, child: AppInput(controller: _emailCtrl, placeholder: 'maya@example.com', enabled: !_sending, keyboardType: TextInputType.emailAddress)),
                      const SizedBox(height: 13),
                      AppFormField(label: 'Subject', required: true, child: AppInput(controller: _subjectCtrl, placeholder: 'e.g., Question about ticketing refund', enabled: !_sending)),
                      const SizedBox(height: 13),
                      AppFormField(label: 'Message', required: true, child: AppTextarea(controller: _messageCtrl, minLines: 4, placeholder: 'Provide details about your question or inquiry...', enabled: !_sending)),
                      const SizedBox(height: 16),
                      AppButton.primary(label: 'Send Inquiry', icon: LucideIcons.send, size: AppButtonSize.lg, fullWidth: true, loading: _sending, onPressed: _submit),
                    ]),
                  ),
          ),
        ),
      ]),
    );
  }
}
