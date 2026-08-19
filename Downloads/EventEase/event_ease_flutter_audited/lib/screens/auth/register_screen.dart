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
import '../../data/models/models.dart';
import '../../widgets/success_alert.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  UserRole _role = UserRole.attendee;
  final Map<String, String> _errors = {};

  final _emailRegex = RegExp(r'^\S+@\S+\.\S+$');
  final _phoneRegex = RegExp(r'^\+?[0-9()\s-]{7,}$');

  bool _validate() {
    final errs = <String, String>{};
    if (_nameCtrl.text.trim().isEmpty) errs['name'] = 'Full Name is required.';
    if (_emailCtrl.text.trim().isEmpty) {
      errs['email'] = 'Email address is required.';
    } else if (!_emailRegex.hasMatch(_emailCtrl.text.trim())) {
      errs['email'] = 'Please enter a valid email address.';
    }
    if (_phoneCtrl.text.trim().isNotEmpty && !_phoneRegex.hasMatch(_phoneCtrl.text.trim())) {
      errs['phone'] = 'Please enter a valid phone number format.';
    }
    if (_passwordCtrl.text.isEmpty) {
      errs['password'] = 'Password is required.';
    } else if (_passwordCtrl.text.length < 6) {
      errs['password'] = 'Password must be at least 6 characters.';
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      errs['confirmPassword'] = 'Passwords do not match.';
    }
    setState(() {
      _errors.clear();
      _errors.addAll(errs);
    });
    return errs.isEmpty;
  }

  Future<void> _handleSubmit() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      await Get.find<AuthController>().register(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        password: _passwordCtrl.text,
        role: _role,
      );
      if (mounted) showSuccessAlert(context, 'Registration successful');
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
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
                InkWell(
                  onTap: () => nav.resetToAuth(AppScreen.login),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(LucideIcons.arrowLeft, size: 15, color: AppColors.stone300),
                    const SizedBox(width: 6),
                    Text('Back to Sign In', style: AppText.body(size: 12, color: AppColors.stone300)),
                  ]),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 14),
                Text("Let's make your next event count.", style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.cream, height: 1.2))
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0),
                const SizedBox(height: 5),
                Text('Join thousands discovering art, technology, culinary, and community experiences.',
                    style: AppText.body(size: 12, color: AppColors.stone300, height: 1.4)),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppFormField(
                        label: 'Full Name',
                        error: _errors['name'],
                        required: true,
                        child: AppInput(controller: _nameCtrl, placeholder: 'e.g. Maya Linwood', icon: LucideIcons.user, hasError: _errors['name'] != null, enabled: !_loading),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Email Address',
                        error: _errors['email'],
                        required: true,
                        child: AppInput(controller: _emailCtrl, placeholder: 'name@example.com', icon: LucideIcons.mail, hasError: _errors['email'] != null, enabled: !_loading, keyboardType: TextInputType.emailAddress),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Phone Number',
                        error: _errors['phone'],
                        helper: _errors['phone'] == null ? 'Optional for SMS ticket reminders' : null,
                        child: AppInput(controller: _phoneCtrl, placeholder: '+1 (555) 000-0000', icon: LucideIcons.phone, hasError: _errors['phone'] != null, enabled: !_loading, keyboardType: TextInputType.phone),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Password',
                        error: _errors['password'],
                        required: true,
                        child: AppInput(controller: _passwordCtrl, placeholder: 'Minimum 6 characters', icon: LucideIcons.lock, hasError: _errors['password'] != null, enabled: !_loading, obscureText: true),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Confirm Password',
                        error: _errors['confirmPassword'],
                        required: true,
                        child: AppInput(controller: _confirmCtrl, placeholder: 'Re-enter password', icon: LucideIcons.lock, hasError: _errors['confirmPassword'] != null, enabled: !_loading, obscureText: true),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Register As',
                        required: true,
                        helper: 'Choose the role that best describes how you\'ll use EventEase.',
                        child: _RoleDropdown(
                          value: _role,
                          onChanged: (r) => setState(() => _role = r ?? UserRole.attendee),
                          enabled: !_loading,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton.primary(label: 'Create Account', icon: LucideIcons.arrowRight, size: AppButtonSize.lg, fullWidth: true, loading: _loading, onPressed: _handleSubmit),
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
                        const TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Login',
                          style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.cream),
                          recognizer: (TapGestureRecognizer()..onTap = () => nav.resetToAuth(AppScreen.login)),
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


class _RoleDropdown extends StatelessWidget {
  final UserRole value;
  final ValueChanged<UserRole?> onChanged;
  final bool enabled;

  const _RoleDropdown({required this.value, required this.onChanged, this.enabled = true});

  static const _roles = [UserRole.attendee, UserRole.organizer, UserRole.admin];

  IconData _iconFor(UserRole r) => switch (r) {
        UserRole.attendee => LucideIcons.user,
        UserRole.organizer => LucideIcons.briefcase,
        UserRole.admin => LucideIcons.shieldCheck,
      };

  String _labelFor(UserRole r) => switch (r) {
        UserRole.attendee => 'Attendee',
        UserRole.organizer => 'Organizer',
        UserRole.admin => 'Admin',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: enabled ? AppColors.surface : AppColors.stone100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stone300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<UserRole>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          icon: const Padding(padding: EdgeInsets.only(right: 8), child: Icon(LucideIcons.chevronDown, size: 16, color: AppColors.stone400)),
          selectedItemBuilder: (context) => _roles
              .map((r) => Row(
                    children: [
                      Icon(_iconFor(r), size: 16, color: AppColors.forest),
                      const SizedBox(width: 8),
                      Text(_labelFor(r), style: AppText.body(size: 13.5, weight: FontWeight.w700, color: AppColors.stone900)),
                    ],
                  ))
              .toList(),
          items: _roles.map((r) {
            final selected = r == value;
            return DropdownMenuItem<UserRole>(
              value: r,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? AppColors.forest : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(_iconFor(r), size: 16, color: selected ? AppColors.emerald300 : AppColors.stone500),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _labelFor(r),
                        style: AppText.body(size: 13.5, weight: FontWeight.w700, color: selected ? AppColors.cream : AppColors.stone800),
                      ),
                    ),
                    if (selected) const Icon(LucideIcons.check, size: 15, color: AppColors.emerald300),
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
