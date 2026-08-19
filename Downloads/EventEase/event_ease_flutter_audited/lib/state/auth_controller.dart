import 'package:get/get.dart';
import '../data/models/models.dart';
import '../services/data_service.dart';
import 'toast_controller.dart';

class AuthController extends GetxController {
  final DataService _service = DataService.instance;
  ToastController get _toast => Get.find<ToastController>();

  final Rxn<AppUser> currentUser = Rxn<AppUser>();
  final isLoading = true.obs;
  final unreadCount = 0.obs;

  UserRole? get currentRole => currentUser.value?.role;

  Future<void> refreshNotificationsCount() async {
    final user = currentUser.value;
    if (user == null) {
      unreadCount.value = 0;
      return;
    }
    try {
      unreadCount.value = await _service.getUnreadCount(user.id);
    } catch (_) {
      // silent
    }
  }

  Future<void> refreshUser() async {
    try {
      final user = await _service.getCurrentUser();
      currentUser.value = user;
      if (user != null) {
        unreadCount.value = await _service.getUnreadCount(user.id);
      }
    } catch (_) {
      currentUser.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<AppUser> login(String email, [String? password]) async {
    try {
      isLoading.value = true;
      final user = await _service.login(email, password);
      currentUser.value = user;
      unreadCount.value = await _service.getUnreadCount(user.id);
      _toast.success('Welcome back, ${user.name}!');
      return user;
    } catch (err) {
      _toast.error('Login Failed', _msg(err));
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<AppUser> register({
    required String name,
    required String email,
    String? phone,
    String? password,
    UserRole role = UserRole.attendee,
  }) async {
    try {
      isLoading.value = true;
      final user = await _service.register(name: name, email: email, phone: phone, password: password, role: role);
      currentUser.value = user;
      unreadCount.value = 1;
      _toast.success('Account Created', 'Welcome to EventEase, ${user.name}!');
      return user;
    } catch (err) {
      _toast.error('Registration Failed', _msg(err));
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<AppUser> completeProfileOnboarding({
    required String name,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) async {
    final user = currentUser.value;
    if (user == null) throw Exception('No user logged in.');
    try {
      isLoading.value = true;
      final updated = await _service.completeProfileOnboarding(
        user.id,
        name: name,
        phone: phone,
        bio: bio,
        avatarUrl: avatarUrl,
      );
      currentUser.value = updated;
      _toast.success('Profile Completed', 'You are all set, ${updated.name}!');
      return updated;
    } catch (err) {
      _toast.error('Profile Setup Failed', _msg(err));
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }


  Future<AppUser> continueAsGuest() async {
    final guest = AppUser(
      id: 'guest',
      name: 'Guest Explorer',
      email: 'guest@eventease.io',
      role: UserRole.attendee,
      status: UserStatus.active,
      profileCompleted: true,
      isGuest: true,
      createdAt: DateTime.now().toIso8601String(),
    );
    currentUser.value = guest;
    unreadCount.value = 0;
    isLoading.value = false;
    _toast.info('Browsing as Guest', 'Create a free account anytime to register for events.');
    return guest;
  }

  Future<AppUser> quickSwitch(String userId) async {
    try {
      isLoading.value = true;
      final user = await _service.quickSwitchUser(userId);
      currentUser.value = user;
      unreadCount.value = await _service.getUnreadCount(user.id);
      _toast.success('Switched role to ${user.role.label.toUpperCase()}', 'Logged in as ${user.name}');
      return user;
    } catch (err) {
      _toast.error('Switch Failed', _msg(err));
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }


  void endGuestSession() {
    if (currentUser.value?.isGuest == true) {
      currentUser.value = null;
      unreadCount.value = 0;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _service.logout();
      currentUser.value = null;
      unreadCount.value = 0;
      _toast.success('Logged out', 'You have been signed out safely.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<AppUser> updateProfile({String? name, String? email, String? phone, String? avatarUrl}) async {
    final user = currentUser.value;
    if (user == null) throw Exception('No user logged in.');
    try {
      final updated = await _service.updateProfile(user.id, name: name, email: email, phone: phone, avatarUrl: avatarUrl);
      currentUser.value = updated;
      _toast.success('Profile Updated', 'Your profile details have been saved.');
      return updated;
    } catch (err) {
      _toast.error('Update Failed', _msg(err));
      rethrow;
    }
  }

  Future<AppUser> requestOrganizerRole() async {
    final user = currentUser.value;
    if (user == null) throw Exception('No user logged in.');
    try {
      final updated = await _service.requestOrganizerRole(user.id);
      currentUser.value = updated;
      _toast.success('Application Submitted', 'Your Organizer verification is pending Admin approval.');
      return updated;
    } catch (err) {
      _toast.error('Request Failed', _msg(err));
      rethrow;
    }
  }

  void updateCurrentUser(AppUser Function(AppUser current) updater) {
    final user = currentUser.value;
    if (user == null) return;
    currentUser.value = updater(user);
  }

  Future<void> refreshNotifications() async => refreshNotificationsCount();

  String _msg(Object err) => err.toString().replaceFirst('Exception: ', '');
}
