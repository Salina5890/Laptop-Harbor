import 'package:get/get.dart';
import '../data/models/models.dart';
import 'auth_controller.dart';


class AppScreen {
  AppScreen._();

  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const profileOnboarding = 'profile-onboarding';
  static const forgotPassword = 'forgot-password';

  static const tabs = 'tabs';

  static const eventDetails = 'event-details';
  static const registrationConfirm = 'registration-confirm';
  static const qrPass = 'qr-pass';
  static const leaveFeedback = 'leave-feedback';
  static const notifications = 'notifications';
  static const editProfile = 'edit-profile';
  static const changePassword = 'change-password';
  static const notificationPreferences = 'notification-preferences';
  static const about = 'about';
  static const contactUs = 'contact-us';
  static const digitalCertificate = 'digital-certificate';

  static const createEvent = 'create-event';
  static const editEvent = 'edit-event';
  static const attendanceScanner = 'attendance-scanner';
  static const organizerFeedback = 'organizer-feedback';
}

class _NavState {
  final String screen;
  final Map<String, String> params;
  _NavState(this.screen, this.params);
}

class NavigationController extends GetxController {
  final currentScreen = AppScreen.splash.obs;
  final screenParams = <String, String>{}.obs;
  final activeTab = 'home'.obs;

  final List<_NavState> _stack = [];

  bool get canGoBack => _stack.isNotEmpty || currentScreen.value != AppScreen.tabs;

  void navigate(String screen, [Map<String, String> params = const {}]) {
    if (screen == AppScreen.tabs) {
      _stack.clear();
      currentScreen.value = AppScreen.tabs;
      screenParams.value = params;
      return;
    }

    _stack.add(_NavState(currentScreen.value, Map.of(screenParams)));
    currentScreen.value = screen;
    screenParams.value = params;
  }

  void goBack() {
    if (_stack.isNotEmpty) {
      final prev = _stack.removeLast();
      currentScreen.value = prev.screen;
      screenParams.value = prev.params;
    } else {
      currentScreen.value = AppScreen.tabs;
      screenParams.value = {};
    }
  }

  void setActiveTab(String tab) {
    activeTab.value = tab;
    currentScreen.value = AppScreen.tabs;
    screenParams.value = {};
    _stack.clear();
  }

  void resetToAuth([String screen = AppScreen.login]) {
    _stack.clear();
    screenParams.value = {};
    currentScreen.value = screen;
  }

  void handleAuthChange(AuthController auth) {
    if (auth.isLoading.value) return;

    final user = auth.currentUser.value;
    if (user != null) {
      if (user.profileCompleted == false) {
        currentScreen.value = AppScreen.profileOnboarding;
        _stack.clear();
      } else if (currentScreen.value == AppScreen.splash ||
          currentScreen.value == AppScreen.login ||
          currentScreen.value == AppScreen.register ||
          currentScreen.value == AppScreen.profileOnboarding) {
        currentScreen.value = AppScreen.tabs;
        if (user.role.label == 'attendee') {
          activeTab.value = 'home';
        } else {
          activeTab.value = 'dashboard';
        }
        _stack.clear();
      }
    } else {
      if (currentScreen.value != AppScreen.splash &&
          currentScreen.value != AppScreen.login &&
          currentScreen.value != AppScreen.register &&
          currentScreen.value != AppScreen.forgotPassword) {
        currentScreen.value = AppScreen.login;
        _stack.clear();
      }
    }
  }
}
