import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/models/models.dart';
import '../screens/admin/admin_approvals_screen.dart';
import '../screens/admin/admin_events_screen.dart';
import '../screens/admin/admin_overview_screen.dart';
import '../screens/admin/admin_profile_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/attendee/attendee_home_screen.dart';
import '../screens/attendee/digital_certificate_screen.dart';
import '../screens/attendee/discover_events_screen.dart';
import '../screens/attendee/event_details_screen.dart';
import '../screens/attendee/favorites_screen.dart';
import '../screens/attendee/feedback_screen.dart';
import '../screens/attendee/my_events_screen.dart';
import '../screens/attendee/notifications_screen.dart';
import '../screens/attendee/profile_screen.dart';
import '../screens/attendee/profile_sub_screens.dart';
import '../screens/attendee/qr_pass_screen.dart';
import '../screens/attendee/registration_confirmation_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/profile_onboarding_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/organizer/attendance_scanner_screen.dart';
import '../screens/organizer/create_edit_event_screen.dart';
import '../screens/organizer/organizer_dashboard_screen.dart';
import '../screens/organizer/organizer_events_screen.dart';
import '../screens/organizer/organizer_feedback_screen.dart';
import '../screens/organizer/organizer_participants_screen.dart';
import '../state/auth_controller.dart';
import '../state/navigation_controller.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/ee_app_bar.dart';
import '../widgets/toast_overlay.dart';
import 'theme/app_colors.dart';
import 'theme/app_text_styles.dart';

const _kOrganizerRoutes = {
  AppScreen.createEvent,
  AppScreen.editEvent,
  AppScreen.attendanceScanner,
  AppScreen.organizerFeedback,
};


class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final nav = Get.find<NavigationController>();

    return Material(
      color: AppColors.creamCard,
      child: Stack(
        children: [
          Obx(() {
            if (auth.isLoading.value) {
              return Container(
                color: AppColors.creamCard,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  color: AppColors.forest,
                  strokeWidth: 3,
                ),
              );
            }

            final user = auth.currentUser.value;

            // Auth routing
            if (user == null) {
              return switch (nav.currentScreen.value) {
                AppScreen.splash => const SplashScreen(),
                AppScreen.register => const RegisterScreen(),
                AppScreen.forgotPassword => const ForgotPasswordScreen(),
                _ => const LoginScreen(),
              };
            }

            if (user.profileCompleted == false ||
                nav.currentScreen.value == AppScreen.profileOnboarding) {
              return const ProfileOnboardingScreen();
            }

            final stackScreen = _renderStackScreen(nav, user);

            return Column(
              children: [
                const EEAppBar(),
                Expanded(
                  child: stackScreen ?? _renderTabContent(nav, user),
                ),
                const BottomNav(),
              ],
            );
          }),
          const ToastOverlay(),
        ],
      ),
    );
  }

  Widget? _renderStackScreen(NavigationController nav, AppUser user) {
    final screen = nav.currentScreen.value;
    if (screen == AppScreen.tabs) return null;

    final isOrganizerRoute = _kOrganizerRoutes.contains(screen);
    if (isOrganizerRoute &&
        user.role != UserRole.organizer &&
        user.role != UserRole.admin) {
      return _accessRestricted(nav);
    }

    return switch (screen) {
      AppScreen.eventDetails => const EventDetailsScreen(),
      AppScreen.registrationConfirm => const RegistrationConfirmationScreen(),
      AppScreen.qrPass => const QRPassScreen(),
      AppScreen.leaveFeedback => const FeedbackScreen(),
      AppScreen.notifications => const NotificationsScreen(),
      AppScreen.editProfile => const EditProfileScreen(),
      AppScreen.changePassword => const ChangePasswordScreen(),
      AppScreen.notificationPreferences =>
        const NotificationPreferencesScreen(),
      AppScreen.about => const AboutScreen(),
      AppScreen.contactUs => const ContactUsScreen(),
      AppScreen.digitalCertificate => const DigitalCertificateScreen(),
      AppScreen.createEvent ||
      AppScreen.editEvent => const CreateEditEventScreen(),
      AppScreen.attendanceScanner => const AttendanceScannerScreen(),
      AppScreen.organizerFeedback => const OrganizerFeedbackScreen(),
      _ => null,
    };
  }

  Widget _accessRestricted(NavigationController nav) {
    return Container(
      color: AppColors.screenBg,
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.amber100,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.shieldAlert,
              size: 28,
              color: AppColors.amber800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Access Restricted',
            style: AppText.display(
              size: 16,
              weight: FontWeight.w700,
              color: AppColors.stone900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'This workspace requires verified Event Organizer or Administrator privileges.',
            textAlign: TextAlign.center,
            style: AppText.body(
              size: 11.5,
              color: AppColors.stone600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => nav.navigate(AppScreen.tabs),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.forest,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Return to Dashboard',
              style: AppText.body(
                size: 12,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderTabContent(NavigationController nav, AppUser user) {
    if (user.role == UserRole.organizer) {
      return switch (nav.activeTab.value) {
        'dashboard' => const OrganizerDashboardScreen(),
        'my-events' => const OrganizerEventsScreen(),
        'create-event' => const CreateEditEventScreen(),
        'participants' => const OrganizerParticipantsScreen(),
        'profile' => const ProfileScreen(),
        _ => const OrganizerDashboardScreen(),
      };
    }

    if (user.role == UserRole.admin) {
      return switch (nav.activeTab.value) {
        'dashboard' => const AdminOverviewScreen(),
        'approvals' => const AdminApprovalsScreen(),
        'users' => const AdminUsersScreen(),
        'events' => const AdminEventsScreen(),
        'profile' => const AdminProfileScreen(),
        _ => const AdminOverviewScreen(),
      };
    }

    return switch (nav.activeTab.value) {
      'home' => const AttendeeHomeScreen(),
      'discover' => const DiscoverEventsScreen(),
      'my-events' => const MyEventsScreen(),
      'favorites' => const FavoritesScreen(),
      'profile' => const ProfileScreen(),
      _ => const AttendeeHomeScreen(),
    };
  }
}
