import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../state/toast_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';
import '../../widgets/logo_mark.dart';

enum _Step { request, sent, reset }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  _Step _step = _Step.request;
  final _emailCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  final _emailRegex = RegExp(r'^\S+@\S+\.\S+$');

  Future<void> _handleRequestReset() async {
    if (_emailCtrl.text.trim().isEmpty || !_emailRegex.hasMatch(_emailCtrl.text.trim())) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }
    setState(() => _error = null);
    try {
      setState(() => _loading = true);
      await DataService.instance.resetPassword(_emailCtrl.text.trim());
      setState(() => _step = _Step.sent);
      Get.find<ToastController>().success('Reset Link Prepared', 'Verification token sent to your email.');
    } catch (err) {
      setState(() => _error = err.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleSetNewPassword() async {
    if (_newPasswordCtrl.text.isEmpty || _newPasswordCtrl.text.length < 6) {
      setState(() => _error = 'New password must be at least 6 characters.');
      return;
    }
    if (_newPasswordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() => _error = null);
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    Get.find<ToastController>().success('Password Updated', 'Your password has been reset successfully.');
    Get.find<NavigationController>().resetToAuth(AppScreen.login);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Scaffold(
      backgroundColor: AppColors.forest,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => nav.resetToAuth(AppScreen.login),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone300),
                    const SizedBox(width: 6),
                    Text('Back to Sign In', style: AppText.body(size: 12, color: AppColors.stone300)),
                  ]),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.2))),
                    alignment: Alignment.center,
                    child: const LogoMark(size: LogoSize.sm, variant: LogoVariant.creamOnGreen),
                  ),
                  const SizedBox(width: 10),
                  Text('EventEase', style: AppText.display(size: 20, weight: FontWeight.w700, color: AppColors.cream)),
                ]),
                const SizedBox(height: 20),
                if (_step == _Step.request) _requestStep(),
                if (_step == _Step.sent) _sentStep(),
                if (_step == _Step.reset) _resetStep(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _requestStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reset your password.', style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream, height: 1.2)),
        const SizedBox(height: 6),
        Text('Enter the email associated with your account and we will simulate a recovery token.',
            style: AppText.body(size: 12, color: AppColors.stone300, height: 1.4)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
          child: Column(children: [
            AppFormField(
              label: 'Account Email',
              error: _error,
              required: true,
              child: AppInput(controller: _emailCtrl, placeholder: 'name@example.com', icon: LucideIcons.mail, hasError: _error != null, enabled: !_loading, keyboardType: TextInputType.emailAddress),
            ),
            const SizedBox(height: 16),
            AppButton.primary(label: 'Send Reset Link', size: AppButtonSize.lg, fullWidth: true, loading: _loading, onPressed: _handleRequestReset),
          ]),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _sentStep() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: AppColors.emerald100, borderRadius: BorderRadius.circular(18)),
            alignment: Alignment.center,
            child: const Icon(LucideIcons.checkCircle2, size: 30, color: AppColors.emerald700),
          ),
          const SizedBox(height: 12),
          Text('Reset Link Sent!', style: AppText.display(size: 19, weight: FontWeight.w700, color: AppColors.stone900)),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppText.body(size: 12, color: AppColors.stone600, height: 1.4),
              children: [
                const TextSpan(text: 'We generated a secure reset session for '),
                TextSpan(text: _emailCtrl.text, style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.stone900)),
                const TextSpan(text: '. Click below to set a new password.'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppButton.primary(label: 'Set New Password Now', icon: LucideIcons.keyRound, fullWidth: true, onPressed: () => setState(() => _step = _Step.reset)),
          const SizedBox(height: 8),
          AppButton.secondary(label: 'Back to Sign In', fullWidth: true, onPressed: () => Get.find<NavigationController>().resetToAuth(AppScreen.login)),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _resetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Create new password.', style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream, height: 1.2)),
        const SizedBox(height: 6),
        Text('Choose a strong password with at least 6 characters.', style: AppText.body(size: 12, color: AppColors.stone300, height: 1.4)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
          child: Column(children: [
            AppFormField(
              label: 'New Password',
              error: _error,
              required: true,
              child: AppInput(controller: _newPasswordCtrl, placeholder: 'Minimum 6 characters', icon: LucideIcons.lock, hasError: _error != null, enabled: !_loading, obscureText: true),
            ),
            const SizedBox(height: 13),
            AppFormField(
              label: 'Confirm New Password',
              required: true,
              child: AppInput(controller: _confirmCtrl, placeholder: 'Re-enter password', icon: LucideIcons.lock, enabled: !_loading, obscureText: true),
            ),
            const SizedBox(height: 16),
            AppButton.primary(label: 'Update Password & Sign In', size: AppButtonSize.lg, fullWidth: true, loading: _loading, onPressed: _handleSetNewPassword),
          ]),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }
}
