import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';
import '../../widgets/logo_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _emailError;
  String? _passwordError;

  final _emailRegex = RegExp(r'^\S+@\S+\.\S+$');

  bool _validate() {
    String? emailErr;
    String? passErr;
    if (_emailCtrl.text.trim().isEmpty) {
      emailErr = 'Email address is required.';
    } else if (!_emailRegex.hasMatch(_emailCtrl.text.trim())) {
      emailErr = 'Please enter a valid email address.';
    }
    if (_passwordCtrl.text.isEmpty) {
      passErr = 'Password is required.';
    } else if (_passwordCtrl.text.length < 6) {
      passErr = 'Password must be at least 6 characters.';
    }
    setState(() {
      _emailError = emailErr;
      _passwordError = passErr;
    });
    return emailErr == null && passErr == null;
  }

  Future<void> _handleLogin() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      await Get.find<AuthController>().login(_emailCtrl.text.trim(), _passwordCtrl.text);
    } catch (_) {
      // toast shown in controller
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Scaffold(
      backgroundColor: AppColors.forest,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.forestDark, AppColors.forest],
          ),
        ),
        child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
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
                Text('Welcome back.', style: AppText.display(size: 28, weight: FontWeight.w700, color: AppColors.cream, height: 1.15))
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: 6),
                Text('Discover curated gatherings, register your passes, and manage events.',
                    style: AppText.body(size: 12, color: AppColors.stone300, height: 1.4)),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppFormField(
                        label: 'Email Address',
                        error: _emailError,
                        required: true,
                        child: AppInput(
                          controller: _emailCtrl,
                          placeholder: 'name@example.com',
                          icon: LucideIcons.mail,
                          hasError: _emailError != null,
                          enabled: !_loading,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppFormField(
                        label: 'Password',
                        error: _passwordError,
                        required: true,
                        child: AppInput(
                          controller: _passwordCtrl,
                          placeholder: '••••••••',
                          icon: LucideIcons.lock,
                          hasError: _passwordError != null,
                          enabled: !_loading,
                          obscureText: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => nav.resetToAuth(AppScreen.forgotPassword),
                          child: Text('Forgot password?', style: AppText.body(size: 12, weight: FontWeight.w700, color: AppColors.forest)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppButton.primary(label: 'Sign In', icon: LucideIcons.arrowRight, size: AppButtonSize.lg, fullWidth: true, loading: _loading, onPressed: _handleLogin),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppText.body(size: 12, color: AppColors.stone300),
                      children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'Create one now',
                          style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.cream),
                          recognizer: (TapGestureRecognizer()..onTap = () => nav.resetToAuth(AppScreen.register)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

}
