import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:convert';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/form_field.dart';
import '../../widgets/logo_mark.dart';

class ProfileOnboardingScreen extends StatefulWidget {
  const ProfileOnboardingScreen({super.key});

  @override
  State<ProfileOnboardingScreen> createState() => _ProfileOnboardingScreenState();
}

class _ProfileOnboardingScreenState extends State<ProfileOnboardingScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bioCtrl;
  late String _avatarUrl;
  bool _loading = false;
  final Map<String, String> _errors = {};

  final _phoneRegex = RegExp(r'^\+?[0-9()\s-]{7,}$');

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().currentUser.value;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
    _avatarUrl = user?.avatarUrl ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64 = base64Encode(bytes);
      setState(() {
        _avatarUrl = 'data:image/jpeg;base64,$base64';
      });
    }
  }

  bool _validate() {
    final errs = <String, String>{};
    if (_nameCtrl.text.trim().isEmpty) errs['name'] = 'Please provide your display name.';
    if (_phoneCtrl.text.trim().isNotEmpty && !_phoneRegex.hasMatch(_phoneCtrl.text.trim())) {
      errs['phone'] = 'Please enter a valid phone number format.';
    }
    setState(() {
      _errors.clear();
      _errors.addAll(errs);
    });
    return errs.isEmpty;
  }

  Future<void> _handleComplete() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      final updated = await Get.find<AuthController>().completeProfileOnboarding(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        avatarUrl: _avatarUrl.isEmpty ? null : _avatarUrl,
      );
      final nav = Get.find<NavigationController>();
      nav.setActiveTab(updated.role == UserRole.attendee ? 'home' : 'dashboard');
      nav.navigate(AppScreen.tabs);
    } catch (_) {
      // toast shown in controller
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser.value;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.forestLight)),
                    alignment: Alignment.center,
                    child: const LogoMark(size: LogoSize.sm, variant: LogoVariant.creamOnGreen),
                  ),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('EventEase', style: AppText.display(size: 16, weight: FontWeight.w700, color: AppColors.forest)),
                    Row(children: [
                      const Icon(LucideIcons.userPlus, size: 10, color: AppColors.emerald800),
                      const SizedBox(width: 3),
                      Text('FIRST-TIME ACCOUNT SETUP', style: AppText.body(size: 9.5, weight: FontWeight.w800, color: AppColors.emerald800, letterSpacing: 0.4)),
                    ]),
                  ]),
                ]),
                const SizedBox(height: 16),
                Text('Complete your profile.', style: AppText.display(size: 22, weight: FontWeight.w700, color: AppColors.forest, height: 1.2))
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: 4),
                Text('Personalize your account details to start reserving passes and joining exclusive events.',
                    style: AppText.body(size: 12, color: AppColors.stone600, height: 1.4)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.stone200.withValues(alpha: 0.8))),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(999),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.stone100, border: Border.all(color: AppColors.stone200)),
                              alignment: Alignment.center,
                              child: ClipOval(
                                child: _avatarUrl.isEmpty
                                    ? const Icon(LucideIcons.userRound, size: 44, color: AppColors.stone400)
                                    : (_avatarUrl.startsWith('data:')
                                        ? Image.memory(base64Decode(_avatarUrl.split(',')[1]), width: 88, height: 88, fit: BoxFit.cover)
                                        : Image.network(
                                            _avatarUrl,
                                            width: 88,
                                            height: 88,
                                            fit: BoxFit.cover,
                                            errorBuilder: (ctx, err, stack) => const Icon(LucideIcons.userRound, size: 44, color: AppColors.stone400),
                                          )),
                              ),
                            ),
                            Positioned(
                              bottom: -2,
                              right: -2,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.forest, border: Border.all(color: AppColors.surface, width: 2.5)),
                                alignment: Alignment.center,
                                child: const Icon(LucideIcons.plus, size: 16, color: AppColors.amber300),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('Tap to add a profile photo (optional)', style: AppText.body(size: 10.5, weight: FontWeight.w600, color: AppColors.stone500)),
                      const SizedBox(height: 18),
                      AppFormField(
                        label: 'Display Name',
                        error: _errors['name'],
                        required: true,
                        child: AppInput(controller: _nameCtrl, placeholder: 'e.g. Maya Linwood', icon: LucideIcons.user, hasError: _errors['name'] != null, enabled: !_loading),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Phone Number',
                        error: _errors['phone'],
                        helper: _errors['phone'] == null ? 'Used for SMS event check-in reminders & emergency updates' : null,
                        child: AppInput(controller: _phoneCtrl, placeholder: '+1 (555) 000-0000', icon: LucideIcons.phone, hasError: _errors['phone'] != null, enabled: !_loading, keyboardType: TextInputType.phone),
                      ),
                      const SizedBox(height: 13),
                      AppFormField(
                        label: 'Bio & Interests',
                        helper: 'Optional: Share your background or favourite event genres',
                        child: AppTextarea(controller: _bioCtrl, placeholder: 'e.g. Urban architecture, experimental food festivals, live indie concerts...', minLines: 2, enabled: !_loading),
                      ),
                      const SizedBox(height: 16),
                      AppButton.primary(label: 'Continue to EventEase', icon: LucideIcons.arrowRight, size: AppButtonSize.lg, fullWidth: true, loading: _loading, onPressed: _handleComplete),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: RichText(
                    text: TextSpan(
                      style: AppText.body(size: 11, color: AppColors.stone500),
                      children: [
                        const TextSpan(text: 'Signed in as '),
                        TextSpan(text: user?.email ?? '', style: AppText.body(size: 11, weight: FontWeight.w700, color: AppColors.stone700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
