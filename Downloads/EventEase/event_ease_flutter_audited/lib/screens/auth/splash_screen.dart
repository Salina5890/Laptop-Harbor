import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../state/auth_controller.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/logo_mark.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _proceed);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _proceed() {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();
    if (auth.isLoading.value) return;

    final user = auth.currentUser.value;
    if (user != null) {
      if (user.profileCompleted == false) {
        nav.navigate(AppScreen.profileOnboarding);
      } else {
        nav.setActiveTab(user.role == UserRole.attendee ? 'home' : 'dashboard');
        nav.navigate(AppScreen.tabs);
      }
    } else {

      nav.resetToAuth(AppScreen.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.forest,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.forestDark, AppColors.forest, AppColors.forestLight],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: 340,
                    height: 340,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [AppColors.emerald400.withValues(alpha: 0.18), Colors.transparent],
                      ),
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1.08, 1.08),
                        duration: 2400.ms,
                        curve: Curves.easeInOut,
                      ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                                boxShadow: [
                                  BoxShadow(color: AppColors.emerald400.withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 4),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const LogoMark(size: LogoSize.xl, variant: LogoVariant.creamOnGreen),
                            )
                                .animate()
                                .fadeIn(duration: 650.ms, curve: Curves.easeOutCubic)
                                .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.easeOutBack)
                                .animate(delay: 800.ms, onPlay: (c) => c.repeat(reverse: true))
                                .scale(begin: const Offset(1, 1), end: const Offset(1.035, 1.035), duration: 1400.ms, curve: Curves.easeInOut),
                            const SizedBox(height: 26),
                            Text('EventEase', style: AppText.display(size: 32, weight: FontWeight.w700, color: AppColors.cream))
                                .animate(delay: 300.ms)
                                .fadeIn(duration: 500.ms)
                                .slideY(begin: 0.3, end: 0),
                            const SizedBox(height: 9),
                            Text('CURATED DISCOVERY & TICKETING',
                                    style: AppText.body(size: 11, weight: FontWeight.w600, color: AppColors.emerald200.withValues(alpha: 0.8), letterSpacing: 2.2))
                                .animate(delay: 450.ms)
                                .fadeIn(duration: 500.ms),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              width: 120,
                              height: 4,
                              child: Stack(children: [
                                Container(color: Colors.white.withValues(alpha: 0.12)),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: 0.42,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(999),
                                        gradient: const LinearGradient(colors: [AppColors.emerald300, AppColors.emerald500]),
                                      ),
                                    ),
                                  )
                                      .animate(onPlay: (c) => c.repeat())
                                      .moveX(begin: -60, end: 190, duration: 1100.ms, curve: Curves.easeInOut),
                                ),
                              ]),
                            ),
                          ).animate(delay: 600.ms).fadeIn(duration: 400.ms),
                          const SizedBox(height: 10),
                          Text('Loading your experiences...', style: AppText.body(size: 11, color: AppColors.stone400))
                              .animate(delay: 600.ms)
                              .fadeIn(duration: 400.ms),
                        ],
                      ),
                    ),
                    Text('EventEase © 2026', style: AppText.body(size: 9.5, color: Colors.white.withValues(alpha: 0.25)))
                        .animate(delay: 700.ms)
                        .fadeIn(duration: 400.ms),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
