import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/mock/mock_data.dart';
import '../data/models/models.dart';
import 'firebase_service.dart';


class DataService {
  DataService._();
  static final DataService instance = DataService._();

  static const _kUsers = 'ee_users';
  static const _kEvents = 'ee_events';
  static const _kRegistrations = 'ee_registrations';
  static const _kFavorites = 'ee_favorites';
  static const _kFeedback = 'ee_feedback';
  static const _kNotifications = 'ee_notifications';
  static const _kGallery = 'ee_gallery';
  static const _kContact = 'ee_contact_messages';
  static const _kCurrentUserId = 'ee_current_user_id';

  late SharedPreferences _prefs;
  bool _ready = false;
  bool useFirebase = false;

  List<AppUser> users = [];
  List<EventItem> events = [];
  List<Registration> registrations = [];
  List<Favorite> favorites = [];
  List<Feedback> feedbackList = [];
  List<AppNotification> notifications = [];
  List<GalleryItem> gallery = [];
  List<ContactMessage> contactMessages = [];
  String? currentUserId;

  Future<void> init() async {
    if (_ready) return;
    _prefs = await SharedPreferences.getInstance();

    users = _load(_kUsers, MockData.initialUsers(), AppUser.fromJson);
    events = _load(_kEvents, MockData.initialEvents(), EventItem.fromJson);
    registrations = _load(_kRegistrations, MockData.initialRegistrations(), Registration.fromJson);
    favorites = _load(_kFavorites, MockData.initialFavorites(), Favorite.fromJson);
    feedbackList = _load(_kFeedback, MockData.initialFeedback(), Feedback.fromJson);
    notifications = _load(_kNotifications, MockData.initialNotifications(), AppNotification.fromJson);
    gallery = _load(_kGallery, MockData.initialGallery(), GalleryItem.fromJson);
    contactMessages = _load(_kContact, MockData.initialContactMessages(), ContactMessage.fromJson);
    currentUserId = _prefs.getString(_kCurrentUserId);

    _ready = true;
  }

  List<T> _load<T>(String key, List<T> seed, T Function(Map<String, dynamic>) fromJson) {
    final saved = _prefs.getString(key);
    if (saved == null) {
      _prefs.setString(key, jsonEncode(seed.map((e) => (e as dynamic).toJson()).toList()));
      return seed;
    }
    try {
      final list = jsonDecode(saved) as List;
      return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return seed;
    }
  }

  void _syncUsers() => _prefs.setString(_kUsers, jsonEncode(users.map((e) => e.toJson()).toList()));
  void _syncEvents() => _prefs.setString(_kEvents, jsonEncode(events.map((e) => e.toJson()).toList()));
  void _syncRegistrations() =>
      _prefs.setString(_kRegistrations, jsonEncode(registrations.map((e) => e.toJson()).toList()));
  void _syncFavorites() =>
      _prefs.setString(_kFavorites, jsonEncode(favorites.map((e) => e.toJson()).toList()));
  void _syncFeedback() =>
      _prefs.setString(_kFeedback, jsonEncode(feedbackList.map((e) => e.toJson()).toList()));
  void _syncNotifications() =>
      _prefs.setString(_kNotifications, jsonEncode(notifications.map((e) => e.toJson()).toList()));
  void _syncContact() =>
      _prefs.setString(_kContact, jsonEncode(contactMessages.map((e) => e.toJson()).toList()));
  void _syncCurrentUser(String? id) {
    currentUserId = id;
    if (id != null) {
      _prefs.setString(_kCurrentUserId, id);
    } else {
      _prefs.remove(_kCurrentUserId);
    }
  }

  String _genId(String prefix) => '${prefix}_${DateTime.now().millisecondsSinceEpoch}';
  Future<void> _delay([int ms = 150]) => Future.delayed(Duration(milliseconds: ms));


  Future<AppUser?> getCurrentUser() async {
    if (useFirebase) return FirebaseService.instance.getCurrentUser();
    await _delay(100);
    if (currentUserId == null) return null;
    try {
      return users.firstWhere((u) => u.id == currentUserId && u.status == UserStatus.active);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser> login(String email, [String? password]) async {
    if (useFirebase) return FirebaseService.instance.login(email, password);
    await _delay(250);
    AppUser? user;
    try {
      user = users.firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (_) {
      throw Exception('Invalid email or password credentials.');
    }
    if (user.status == UserStatus.inactive) {
      throw Exception('This account has been deactivated. Please contact an administrator.');
    }
    _syncCurrentUser(user.id);
    return user;
  }

  Future<AppUser> quickSwitchUser(String userId) async {
    if (useFirebase) {
      final doc = await FirebaseService.instance.updateProfile(userId); // just fetches profile
      return doc;
    }
    await _delay(150);
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) throw Exception('User not found.');
    _syncCurrentUser(users[idx].id);
    return users[idx];
  }

  Future<AppUser> register({
    required String name,
    required String email,
    String? phone,
    String? password,
    UserRole role = UserRole.attendee,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
    }
    await _delay(300);
    final existing = users.any((u) => u.email.toLowerCase() == email.toLowerCase());
    if (existing) {
      throw Exception('An account with this email address already exists.');
    }

    final newUser = AppUser(
      id: _genId('user'),
      name: name.trim(),
      email: email.trim(),
      phone: phone?.trim() ?? '',
      role: role,
      status: UserStatus.active,
      profileCompleted: false,
      avatarUrl: null,
      createdAt: DateTime.now().toIso8601String(),
    );

    users.add(newUser);
    _syncUsers();
    _syncCurrentUser(newUser.id);

    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: newUser.id,
        type: NotificationType.announcement,
        title: 'Welcome to EventEase',
        message: 'Discover immersive experiences, register for tickets, and manage passes seamlessly.',
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return newUser;
  }

  Future<AppUser> completeProfileOnboarding(
    String userId, {
    required String name,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.completeProfileOnboarding(
        userId,
        name: name,
        phone: phone,
        bio: bio,
        avatarUrl: avatarUrl,
      );
    }
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(
      name: name.trim().isNotEmpty ? name.trim() : users[idx].name,
      phone: phone?.trim() ?? users[idx].phone,
      bio: bio?.trim() ?? users[idx].bio,
      avatarUrl: avatarUrl ?? users[idx].avatarUrl,
      profileCompleted: true,
    );
    _syncUsers();
    return users[idx];
  }

  Future<void> logout() async {
    if (useFirebase) return FirebaseService.instance.logout();
    await _delay(150);
    _syncCurrentUser(null);
  }

  Future<AppUser> updateProfile(
    String userId, {
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.updateProfile(
        userId,
        name: name,
        email: email,
        phone: phone,
        avatarUrl: avatarUrl,
      );
    }
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(
      name: name,
      email: email,
      phone: phone,
      avatarUrl: avatarUrl,
    );
    _syncUsers();
    return users[idx];
  }

  Future<AppUser> requestOrganizerRole(String userId) async {
    if (useFirebase) return FirebaseService.instance.requestOrganizerRole(userId);
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(isPendingOrganizer: true);
    _syncUsers();

    final admins = users.where((u) => u.role == UserRole.admin);
    for (final admin in admins) {
      notifications.insert(
        0,
        AppNotification(
          id: '${_genId('notif')}_${admin.id}',
          userId: admin.id,
          type: NotificationType.change,
          title: 'New Organizer Request',
          message: '${users[idx].name} has requested Organizer verification for their account.',
          isRead: false,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    _syncNotifications();

    return users[idx];
  }

  Future<void> changePassword(String userId, String oldPass, String newPass) async {
    if (useFirebase) return FirebaseService.instance.changePassword(userId, oldPass, newPass);
    await _delay(250);
    if (oldPass.isEmpty || oldPass.length < 6) {
      throw Exception('Current password is incorrect.');
    }
    if (newPass.isEmpty || newPass.length < 6) {
      throw Exception('New password must be at least 6 characters.');
    }
  }

  Future<void> resetPassword(String email) async {
    if (useFirebase) return FirebaseService.instance.resetPassword(email);
    await _delay(300);
    final exists = users.any((u) => u.email.toLowerCase() == email.toLowerCase());
    if (!exists) {
      throw Exception('No account found with this email address.');
    }
  }


  Future<List<EventItem>> getAllEvents() async {
    if (useFirebase) return FirebaseService.instance.getAllEvents();
    await _delay();
    return [...events];
  }

  Future<List<EventItem>> getApprovedEvents() async {
    if (useFirebase) return FirebaseService.instance.getApprovedEvents();
    await _delay();
    return events.where((e) => e.status == EventStatus.approved || e.status == EventStatus.completed).toList();
  }

  Future<EventItem?> getEventById(String id) async {
    if (useFirebase) return FirebaseService.instance.getEventById(id);
    await _delay(120);
    try {
      return events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<EventItem>> getEventsByOrganizer(String organizerId) async {
    if (useFirebase) return FirebaseService.instance.getEventsByOrganizer(organizerId);
    await _delay();
    return events.where((e) => e.organizerId == organizerId).toList();
  }

  Future<List<EventItem>> getPendingEvents() async {
    if (useFirebase) return FirebaseService.instance.getPendingEvents();
    await _delay();
    return events.where((e) => e.status == EventStatus.pending).toList();
  }

  Future<EventItem> createEvent({
    required String title,
    required String description,
    required String category,
    required String date,
    required String time,
    String? endTime,
    required String location,
    required String venueName,
    required int capacity,
    required double price,
    required String imageUrl,
    String? rules,
    required String contactEmail,
    String? contactPhone,
    required String organizerId,
    required String organizerName,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.createEvent(
        title: title,
        description: description,
        category: category,
        date: date,
        time: time,
        endTime: endTime,
        location: location,
        venueName: venueName,
        capacity: capacity,
        price: price,
        imageUrl: imageUrl,
        rules: rules,
        contactEmail: contactEmail,
        contactPhone: contactPhone,
        organizerId: organizerId,
        organizerName: organizerName,
      );
    }
    await _delay(250);
    final newEvent = EventItem(
      id: _genId('evt'),
      title: title,
      description: description,
      category: category,
      date: date,
      time: time,
      endTime: endTime,
      location: location,
      venueName: venueName,
      capacity: capacity,
      registeredCount: 0,
      price: price,
      imageUrl: imageUrl,
      rules: rules,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      organizerId: organizerId,
      organizerName: organizerName,
      status: EventStatus.pending,
      createdAt: DateTime.now().toIso8601String(),
    );
    events.insert(0, newEvent);
    _syncEvents();

    final admins = users.where((u) => u.role == UserRole.admin);
    for (final admin in admins) {
      notifications.insert(
        0,
        AppNotification(
          id: '${_genId('notif')}_${admin.id}',
          userId: admin.id,
          type: NotificationType.change,
          title: 'New Event Awaiting Approval',
          message: '"${newEvent.title}" by ${newEvent.organizerName} is ready for review.',
          eventId: newEvent.id,
          isRead: false,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    _syncNotifications();

    return newEvent;
  }

  Future<EventItem> updateEvent(String id, EventItem Function(EventItem current) updater) async {
    if (useFirebase) return FirebaseService.instance.updateEvent(id, updater);
    await _delay(200);
    final idx = events.indexWhere((e) => e.id == id);
    if (idx == -1) throw Exception('Event not found.');

    final current = events[idx];
    final updated = updater(current);
    EventStatus newStatus = updated.status;
    if (updated.status == current.status &&
        current.status == EventStatus.approved &&
        current.registeredCount > 0) {
      newStatus = EventStatus.pending;
    }
    events[idx] = updated.copyWith(status: newStatus);
    _syncEvents();
    return events[idx];
  }

  Future<EventItem> approveEvent(String id) async {
    if (useFirebase) return FirebaseService.instance.approveEvent(id);
    await _delay(200);
    final idx = events.indexWhere((e) => e.id == id);
    if (idx == -1) throw Exception('Event not found.');

    events[idx] = events[idx].copyWith(status: EventStatus.approved, clearRejectionReason: true);
    _syncEvents();

    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: events[idx].organizerId,
        type: NotificationType.announcement,
        title: 'Event Approved!',
        message: 'Your event "${events[idx].title}" has been approved and is now live for discovery.',
        eventId: events[idx].id,
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return events[idx];
  }

  Future<EventItem> rejectEvent(String id, [String reason = 'Did not meet content guidelines']) async {
    if (useFirebase) return FirebaseService.instance.rejectEvent(id, reason);
    await _delay(200);
    final idx = events.indexWhere((e) => e.id == id);
    if (idx == -1) throw Exception('Event not found.');

    events[idx] = events[idx].copyWith(status: EventStatus.rejected, rejectionReason: reason);
    _syncEvents();

    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: events[idx].organizerId,
        type: NotificationType.cancellation,
        title: 'Event Submission Not Approved',
        message: 'Your event "${events[idx].title}" was declined: $reason',
        eventId: events[idx].id,
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return events[idx];
  }

  Future<EventItem> cancelEvent(String id, String reason) async {
    if (useFirebase) return FirebaseService.instance.cancelEvent(id, reason);
    await _delay(200);
    final idx = events.indexWhere((e) => e.id == id);
    if (idx == -1) throw Exception('Event not found.');

    events[idx] = events[idx].copyWith(status: EventStatus.cancelled, cancellationReason: reason);
    _syncEvents();

    registrations = registrations.map((reg) {
      if (reg.eventId == id && reg.status == RegistrationStatus.confirmed) {
        notifications.insert(
          0,
          AppNotification(
            id: '${_genId('notif')}_${reg.userId}',
            userId: reg.userId,
            type: NotificationType.cancellation,
            title: 'Event Cancelled',
            message: 'The event "${events[idx].title}" has been cancelled: $reason.',
            eventId: id,
            isRead: false,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        return reg.copyWith(status: RegistrationStatus.cancelled);
      }
      return reg;
    }).toList();

    _syncRegistrations();
    _syncNotifications();

    return events[idx];
  }

  Future<void> deleteEvent(String id) async {
    if (useFirebase) return FirebaseService.instance.deleteEvent(id);
    await _delay(200);
    events.removeWhere((e) => e.id == id);
    _syncEvents();
  }


  Future<Registration> registerForEvent(
    String userId,
    String eventId, {
    required String userName,
    required String userEmail,
    String? userPhone,
    String? about,
    String? education,
    String? experience,
    String? whyAttending,
    String? city,
    int? age,
    String? budget,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.registerForEvent(
        userId,
        eventId,
        userName: userName,
        userEmail: userEmail,
        userPhone: userPhone,
        about: about,
        education: education,
        experience: experience,
        whyAttending: whyAttending,
        city: city,
        age: age,
        budget: budget,
      );
    }
    await _delay(300);

    final eventIdx = events.indexWhere((e) => e.id == eventId);
    if (eventIdx == -1) throw Exception('Event not found.');
    final event = events[eventIdx];

    if (event.status != EventStatus.approved) {
      throw Exception('This event is not open for registration.');
    }
    if (event.registeredCount >= event.capacity) {
      throw Exception('This event has reached full capacity.');
    }

    final existing = registrations.any(
      (r) => r.userId == userId && r.eventId == eventId && r.status != RegistrationStatus.cancelled,
    );
    if (existing) {
      throw Exception("You have already applied or registered for this event.");
    }

    final randomSuffix = 1000 + Random().nextInt(9000);
    final idSuffix = userId.length >= 4 ? userId.substring(userId.length - 4).toUpperCase() : userId.toUpperCase();
    final newReg = Registration(
      id: _genId('reg'),
      eventId: event.id,
      eventTitle: event.title,
      eventCategory: event.category,
      eventDate: event.date,
      eventTime: event.time,
      eventLocation: event.location,
      eventVenueName: event.venueName,
      eventImageUrl: event.imageUrl,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      userPhone: userPhone,
      about: about,
      education: education,
      experience: experience,
      whyAttending: whyAttending,
      city: city,
      age: age,
      budget: budget,
      qrCode: 'EE-PASS-$randomSuffix-$idSuffix-${event.id.toUpperCase()}',
      ticketCode: 'EE-TKT-$randomSuffix',
      status: RegistrationStatus.pending,
      registeredAt: DateTime.now().toIso8601String(),
    );

    registrations.insert(0, newReg);
    _syncRegistrations();

    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: userId,
        type: NotificationType.confirmation,
        title: 'Registration Confirmed',
        message: 'Your ticket for "${event.title}" is ready. View your pass in My Events.',
        eventId: event.id,
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return newReg;
  }

  Future<List<Registration>> getAllRegistrations() async {
    if (useFirebase) return FirebaseService.instance.getAllRegistrations();
    await _delay(120);
    return [...registrations];
  }

  Future<List<Registration>> getRegistrationsByUser(String userId) async {
    if (useFirebase) return FirebaseService.instance.getRegistrationsByUser(userId);
    await _delay(120);
    return registrations.where((r) => r.userId == userId).toList();
  }

  Future<List<Registration>> getRegistrationsByEvent(String eventId) async {
    if (useFirebase) return FirebaseService.instance.getRegistrationsByEvent(eventId);
    await _delay(120);
    return registrations.where((r) => r.eventId == eventId).toList();
  }

  Future<Registration?> getRegistrationById(String id) async {
    if (useFirebase) return FirebaseService.instance.getRegistrationById(id);
    await _delay(100);
    try {
      return registrations.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Registration> cancelRegistration(String id) async {
    if (useFirebase) return FirebaseService.instance.cancelRegistration(id);
    await _delay(200);
    final idx = registrations.indexWhere((r) => r.id == id);
    if (idx == -1) throw Exception('Registration not found.');
    final reg = registrations[idx];

    if (reg.status == RegistrationStatus.attended) {
      throw Exception('Cannot cancel a registration that has already been checked in.');
    }

    registrations[idx] = reg.copyWith(status: RegistrationStatus.cancelled);
    _syncRegistrations();

    final eventIdx = events.indexWhere((e) => e.id == reg.eventId);
    if (eventIdx != -1 && events[eventIdx].registeredCount > 0) {
      events[eventIdx] = events[eventIdx].copyWith(registeredCount: events[eventIdx].registeredCount - 1);
      _syncEvents();
    }

    return registrations[idx];
  }

  Future<Registration> checkIn(String identifier) async {
    if (useFirebase) return FirebaseService.instance.checkIn(identifier);
    await _delay(250);
    final idx = registrations.indexWhere(
      (r) => r.id == identifier || r.qrCode == identifier || r.ticketCode == identifier,
    );
    if (idx == -1) {
      throw Exception('Invalid QR Pass or Ticket Code. No matching registration found.');
    }
    final reg = registrations[idx];

    if (reg.status == RegistrationStatus.cancelled) {
      throw Exception('This ticket registration was previously cancelled.');
    }
    if (reg.status == RegistrationStatus.attended) {
      throw Exception('Duplicate check-in blocked. Attendee was already checked in earlier.');
    }

    registrations[idx] = reg.copyWith(
      status: RegistrationStatus.attended,
      attendedAt: DateTime.now().toIso8601String(),
    );
    _syncRegistrations();

    return registrations[idx];
  }


  Future<List<EventItem>> getFavoritesByUser(String userId) async {
    if (useFirebase) return FirebaseService.instance.getFavoritesByUser(userId);
    await _delay(100);
    final favEventIds = favorites.where((f) => f.userId == userId).map((f) => f.eventId).toSet();
    return events.where((e) => favEventIds.contains(e.id)).toList();
  }

  Future<bool> isFavorite(String userId, String eventId) async {
    if (useFirebase) return FirebaseService.instance.isFavorite(userId, eventId);
    return favorites.any((f) => f.userId == userId && f.eventId == eventId);
  }

  Future<bool> toggleFavorite(String userId, String eventId) async {
    if (useFirebase) return FirebaseService.instance.toggleFavorite(userId, eventId);
    await _delay(100);
    final idx = favorites.indexWhere((f) => f.userId == userId && f.eventId == eventId);
    if (idx >= 0) {
      favorites.removeAt(idx);
      _syncFavorites();
      return false;
    } else {
      favorites.add(Favorite(
        id: _genId('fav'),
        userId: userId,
        eventId: eventId,
        createdAt: DateTime.now().toIso8601String(),
      ));
      _syncFavorites();
      return true;
    }
  }


  Future<List<Feedback>> getFeedbackByEvent(String eventId) async {
    if (useFirebase) return FirebaseService.instance.getFeedbackByEvent(eventId);
    await _delay(120);
    return feedbackList.where((f) => f.eventId == eventId).toList();
  }

  Future<List<Feedback>> getFeedbackByUser(String userId) async {
    if (useFirebase) return FirebaseService.instance.getFeedbackByUser(userId);
    await _delay(100);
    return feedbackList.where((f) => f.userId == userId).toList();
  }

  Future<List<Feedback>> getAllFeedback() async {
    if (useFirebase) return FirebaseService.instance.getAllFeedback();
    await _delay(120);
    return [...feedbackList];
  }

  Future<Feedback> submitFeedback(String userId, String eventId, int rating, String comment) async {
    if (useFirebase) return FirebaseService.instance.submitFeedback(userId, eventId, rating, comment);
    await _delay(250);
    final event = events.firstWhere((e) => e.id == eventId, orElse: () => throw Exception('Event not found.'));
    final user = users.firstWhere((u) => u.id == userId, orElse: () => throw Exception('User not found.'));

    final existing = feedbackList.any((f) => f.userId == userId && f.eventId == eventId);
    if (existing) {
      throw Exception('You have already submitted feedback for this event.');
    }
    if (rating < 1 || rating > 5) {
      throw Exception('Rating must be between 1 and 5 stars.');
    }

    final newFeedback = Feedback(
      id: _genId('fb'),
      eventId: eventId,
      eventTitle: event.title,
      userId: userId,
      userName: user.name,
      userAvatar: user.avatarUrl,
      rating: rating,
      comment: comment.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    feedbackList.insert(0, newFeedback);
    _syncFeedback();

    final preview = comment.length > 60 ? comment.substring(0, 60) : comment;
    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: event.organizerId,
        type: NotificationType.feedbackRequest,
        title: 'New Feedback Received',
        message: '${user.name} rated "${event.title}" $rating stars: "$preview..."',
        eventId: eventId,
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return newFeedback;
  }


  Future<List<AppNotification>> getNotificationsByUser(String userId) async {
    if (useFirebase) return FirebaseService.instance.getNotificationsByUser(userId);
    await _delay(100);
    return notifications.where((n) => n.userId == userId).toList();
  }

  Future<int> getUnreadCount(String userId) async {
    if (useFirebase) return FirebaseService.instance.getUnreadCount(userId);
    return notifications.where((n) => n.userId == userId && !n.isRead).length;
  }

  Future<void> markNotificationAsRead(String id) async {
    if (useFirebase) return FirebaseService.instance.markNotificationAsRead(id);
    await _delay(60);
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      _syncNotifications();
    }
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    if (useFirebase) return FirebaseService.instance.markAllNotificationsAsRead(userId);
    await _delay(100);
    notifications = notifications.map((n) => n.userId == userId ? n.copyWith(isRead: true) : n).toList();
    _syncNotifications();
  }


  Future<List<ContactMessage>> getAllContactMessages() async {
    if (useFirebase) return FirebaseService.instance.getAllContactMessages();
    await _delay(120);
    return [...contactMessages];
  }

  Future<ContactMessage> submitContactMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    if (useFirebase) {
      return FirebaseService.instance.submitContactMessage(
        name: name,
        email: email,
        subject: subject,
        message: message,
      );
    }
    await _delay(250);
    final newMessage = ContactMessage(
      id: _genId('msg'),
      name: name.trim(),
      email: email.trim(),
      subject: subject.trim(),
      message: message.trim(),
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    contactMessages.insert(0, newMessage);
    _syncContact();

    final admins = users.where((u) => u.role == UserRole.admin);
    for (final admin in admins) {
      notifications.insert(
        0,
        AppNotification(
          id: '${_genId('notif')}_${admin.id}',
          userId: admin.id,
          type: NotificationType.change,
          title: 'New Support Message',
          message: '${newMessage.name} sent: "${newMessage.subject}"',
          isRead: false,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    _syncNotifications();

    return newMessage;
  }


  Future<List<AppUser>> getAllUsers() async {
    if (useFirebase) return FirebaseService.instance.getAllUsers();
    await _delay(120);
    return [...users];
  }

  Future<AppUser> approveOrganizer(String id) async {
    if (useFirebase) return FirebaseService.instance.approveOrganizer(id);
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == id);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(role: UserRole.organizer, isPendingOrganizer: false);
    _syncUsers();

    notifications.insert(
      0,
      AppNotification(
        id: _genId('notif'),
        userId: users[idx].id,
        type: NotificationType.announcement,
        title: 'Organizer Account Approved!',
        message: 'Congratulations! Your organizer privileges are now active. You can create and manage events.',
        isRead: false,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _syncNotifications();

    return users[idx];
  }

  Future<AppUser> deactivateUser(String id) async {
    if (useFirebase) return FirebaseService.instance.deactivateUser(id);
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == id);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(status: UserStatus.inactive);
    _syncUsers();
    return users[idx];
  }

  Future<AppUser> activateUser(String id) async {
    if (useFirebase) return FirebaseService.instance.activateUser(id);
    await _delay(200);
    final idx = users.indexWhere((u) => u.id == id);
    if (idx == -1) throw Exception('User not found.');

    users[idx] = users[idx].copyWith(status: UserStatus.active);
    _syncUsers();
    return users[idx];
  }
}
