import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/models.dart';


class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference get _users => _db.collection('users');
  CollectionReference get _events => _db.collection('events');
  CollectionReference get _regs => _db.collection('registrations');
  CollectionReference get _favs => _db.collection('favorites');
  CollectionReference get _feedback => _db.collection('feedback');
  CollectionReference get _notifs => _db.collection('notifications');
  CollectionReference get _gallery => _db.collection('gallery');
  CollectionReference get _contact => _db.collection('contact_messages');

  String _genId(String prefix) => '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';


  AppUser _userFrom(DocumentSnapshot doc) =>
      AppUser.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});

  EventItem _eventFrom(DocumentSnapshot doc) =>
      EventItem.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});

  Registration _regFrom(DocumentSnapshot doc) =>
      Registration.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});


  Feedback _fbFrom(DocumentSnapshot doc) =>
      Feedback.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});

  AppNotification _notifFrom(DocumentSnapshot doc) =>
      AppNotification.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});

  GalleryItem _galleryFrom(DocumentSnapshot doc) =>
      GalleryItem.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});

  ContactMessage _contactFrom(DocumentSnapshot doc) =>
      ContactMessage.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});



  Future<AppUser?> getCurrentUser() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    try {
      final doc = await _users.doc(fbUser.uid).get();
      if (!doc.exists) return null;
      return _userFrom(doc);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser> login(String email, [String? password]) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: (password ?? '').trim(),
      );
      final doc = await _users.doc(cred.user!.uid).get();
      if (!doc.exists) throw Exception('User profile not found.');
      final user = _userFrom(doc);
      if (user.status == UserStatus.inactive) {
        throw Exception('This account has been deactivated. Please contact an administrator.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authMsg(e));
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
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: (password ?? '').trim(),
      );

      final uid = cred.user!.uid;
      final now = DateTime.now().toIso8601String();

      final newUser = AppUser(
        id: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone?.trim() ?? '',
        role: role,
        status: UserStatus.active,
        profileCompleted: false,

        avatarUrl: null,
        createdAt: now,
      );

      await _users.doc(uid).set(newUser.toJson());

      final notifId = _genId('notif');
      await _notifs.doc(notifId).set({
        ...AppNotification(
          id: notifId,
          userId: uid,
          type: NotificationType.announcement,
          title: 'Welcome to EventEase',
          message:
              'Discover immersive experiences, register for tickets, and manage passes seamlessly.',
          isRead: false,
          createdAt: now,
        ).toJson(),
        'id': notifId,
      });

      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authMsg(e));
    }
  }

  Future<AppUser> completeProfileOnboarding(
    String userId, {
    required String name,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{
      'name': name.trim().isNotEmpty ? name.trim() : null,
      'phone': phone?.trim(),
      'bio': bio?.trim(),
      'avatarUrl': avatarUrl,
      'profileCompleted': true,
    }..removeWhere((_, v) => v == null);
    await _users.doc(userId).update(updates);
    final doc = await _users.doc(userId).get();
    return _userFrom(doc);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<AppUser> updateProfile(
    String userId, {
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{
      'name': ?name,
      'email': ?email,
      'phone': ?phone,
      'avatarUrl': ?avatarUrl,
    };
    await _users.doc(userId).update(updates);
    final doc = await _users.doc(userId).get();
    return _userFrom(doc);
  }

  Future<AppUser> requestOrganizerRole(String userId) async {
    await _users.doc(userId).update({'isPendingOrganizer': true});

    final adminSnap = await _users.where('role', isEqualTo: 'admin').get();
    final userDoc = await _users.doc(userId).get();
    final user = _userFrom(userDoc);

    for (final adminDoc in adminSnap.docs) {
      final notifId = '${_genId('notif')}_${adminDoc.id}';
      await _notifs.doc(notifId).set({
        'id': notifId,
        'userId': adminDoc.id,
        'type': 'change',
        'title': 'New Organizer Request',
        'message': '${user.name} has requested Organizer verification for their account.',
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    final doc = await _users.doc(userId).get();
    return _userFrom(doc);
  }

  Future<void> changePassword(String userId, String oldPass, String newPass) async {
    if (newPass.length < 6) throw Exception('New password must be at least 6 characters.');
    try {
      await _auth.currentUser?.updatePassword(newPass);
    } on FirebaseAuthException catch (e) {
      throw Exception(_authMsg(e));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_authMsg(e));
    }
  }


  Future<List<EventItem>> getAllEvents() async {
    final snap = await _events.orderBy('createdAt', descending: true).get();
    return snap.docs.map(_eventFrom).toList();
  }

  Future<List<EventItem>> getApprovedEvents() async {
    final snap = await _events
        .where('status', whereIn: ['approved', 'completed'])
        .orderBy('date')
        .get();
    return snap.docs.map(_eventFrom).toList();
  }

  Future<EventItem?> getEventById(String id) async {
    final doc = await _events.doc(id).get();
    if (!doc.exists) return null;
    return _eventFrom(doc);
  }

  Future<List<EventItem>> getEventsByOrganizer(String organizerId) async {
    final snap = await _events
        .where('organizerId', isEqualTo: organizerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map(_eventFrom).toList();
  }

  Future<List<EventItem>> getPendingEvents() async {
    final snap = await _events.where('status', isEqualTo: 'pending').get();
    return snap.docs.map(_eventFrom).toList();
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
    final now = DateTime.now().toIso8601String();
    final ref = _events.doc();
    final event = EventItem(
      id: ref.id,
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
      createdAt: now,
    );

    await ref.set({...event.toJson(), 'id': ref.id});

    final adminSnap = await _users.where('role', isEqualTo: 'admin').get();
    for (final adminDoc in adminSnap.docs) {
      final notifId = '${_genId('notif')}_${adminDoc.id}';
      await _notifs.doc(notifId).set({
        'id': notifId,
        'userId': adminDoc.id,
        'type': 'change',
        'title': 'New Event Awaiting Approval',
        'message': '"$title" by $organizerName is ready for review.',
        'eventId': ref.id,
        'isRead': false,
        'createdAt': now,
      });
    }

    return event;
  }

  Future<EventItem> updateEvent(String id, EventItem Function(EventItem current) updater) async {
    final doc = await _events.doc(id).get();
    if (!doc.exists) throw Exception('Event not found.');

    final current = _eventFrom(doc);
    var updated = updater(current);

    EventStatus newStatus = updated.status;
    if (updated.status == current.status &&
        current.status == EventStatus.approved &&
        current.registeredCount > 0) {
      newStatus = EventStatus.pending;
    }
    final finalEvent = EventItem(
      id: updated.id,
      title: updated.title,
      description: updated.description,
      category: updated.category,
      date: updated.date,
      time: updated.time,
      endTime: updated.endTime,
      location: updated.location,
      venueName: updated.venueName,
      capacity: updated.capacity,
      registeredCount: updated.registeredCount,
      price: updated.price,
      imageUrl: updated.imageUrl,
      rules: updated.rules,
      contactEmail: updated.contactEmail,
      contactPhone: updated.contactPhone,
      organizerId: updated.organizerId,
      organizerName: updated.organizerName,
      status: newStatus,
      rejectionReason: updated.rejectionReason,
      cancellationReason: updated.cancellationReason,
      createdAt: updated.createdAt,
      isFeatured: updated.isFeatured,
    );

    await _events.doc(id).set({...finalEvent.toJson(), 'id': id});
    return finalEvent;
  }

  Future<EventItem> approveEvent(String id) async {
    await _events.doc(id).update({
      'status': 'approved',
      'rejectionReason': FieldValue.delete(),
    });

    final doc = await _events.doc(id).get();
    final event = _eventFrom(doc);

    final notifId = _genId('notif');
    await _notifs.doc(notifId).set({
      'id': notifId,
      'userId': event.organizerId,
      'type': 'announcement',
      'title': 'Event Approved!',
      'message': 'Your event "${event.title}" has been approved and is now live for discovery.',
      'eventId': id,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    return event;
  }

  Future<EventItem> rejectEvent(String id, [String reason = 'Did not meet content guidelines']) async {
    await _events.doc(id).update({'status': 'rejected', 'rejectionReason': reason});

    final doc = await _events.doc(id).get();
    final event = _eventFrom(doc);

    final notifId = _genId('notif');
    await _notifs.doc(notifId).set({
      'id': notifId,
      'userId': event.organizerId,
      'type': 'cancellation',
      'title': 'Event Submission Not Approved',
      'message': 'Your event "${event.title}" was declined: $reason',
      'eventId': id,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    return event;
  }

  Future<EventItem> cancelEvent(String id, String reason) async {
    await _events.doc(id).update({'status': 'cancelled', 'cancellationReason': reason});

    final doc = await _events.doc(id).get();
    final event = _eventFrom(doc);

    final regSnap = await _regs
        .where('eventId', isEqualTo: id)
        .where('status', isEqualTo: 'confirmed')
        .get();

    final batch = _db.batch();
    for (final regDoc in regSnap.docs) {
      batch.update(regDoc.reference, {'status': 'cancelled'});
      final notifId = '${_genId('notif')}_${regDoc['userId']}';
      batch.set(_notifs.doc(notifId), {
        'id': notifId,
        'userId': regDoc['userId'],
        'type': 'cancellation',
        'title': 'Event Cancelled',
        'message': 'The event "${event.title}" has been cancelled: $reason.',
        'eventId': id,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
    await batch.commit();

    return event;
  }

  Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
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
    final eventDoc = await _events.doc(eventId).get();
    if (!eventDoc.exists) throw Exception('Event not found.');
    final event = _eventFrom(eventDoc);

    if (event.status != EventStatus.approved) {
      throw Exception('This event is not open for registration.');
    }
    if (event.registeredCount >= event.capacity) {
      throw Exception('This event has reached full capacity.');
    }

    final existingSnap = await _regs
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .get();

    final hasDuplicate = existingSnap.docs.any(
      (d) => d['status'] != 'cancelled',
    );
    if (hasDuplicate) {
      throw Exception('You have already applied or registered for this event.');
    }

    final randomSuffix = 1000 + Random().nextInt(9000);
    final idSuffix = userId.length >= 4
        ? userId.substring(userId.length - 4).toUpperCase()
        : userId.toUpperCase();
    final now = DateTime.now().toIso8601String();
    final ref = _regs.doc();

    final newReg = Registration(
      id: ref.id,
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
      registeredAt: now,
    );

    await ref.set({...newReg.toJson(), 'id': ref.id});

    await _events.doc(eventId).update({
      'registeredCount': FieldValue.increment(1),
    });

    final notifId = _genId('notif');
    await _notifs.doc(notifId).set({
      'id': notifId,
      'userId': userId,
      'type': 'confirmation',
      'title': 'Registration Confirmed',
      'message': 'Your ticket for "${event.title}" is ready. View your pass in My Events.',
      'eventId': event.id,
      'isRead': false,
      'createdAt': now,
    });

    return newReg;
  }

  Future<List<Registration>> getAllRegistrations() async {
    final snap = await _regs.orderBy('registeredAt', descending: true).get();
    return snap.docs.map(_regFrom).toList();
  }

  Future<List<Registration>> getRegistrationsByUser(String userId) async {
    final snap = await _regs
        .where('userId', isEqualTo: userId)
        .orderBy('registeredAt', descending: true)
        .get();
    return snap.docs.map(_regFrom).toList();
  }

  Future<List<Registration>> getRegistrationsByEvent(String eventId) async {
    final snap = await _regs.where('eventId', isEqualTo: eventId).get();
    return snap.docs.map(_regFrom).toList();
  }

  Future<Registration?> getRegistrationById(String id) async {
    final doc = await _regs.doc(id).get();
    if (!doc.exists) return null;
    return _regFrom(doc);
  }

  Future<Registration> cancelRegistration(String id) async {
    final doc = await _regs.doc(id).get();
    if (!doc.exists) throw Exception('Registration not found.');
    final reg = _regFrom(doc);
    if (reg.status == RegistrationStatus.attended) {
      throw Exception('Cannot cancel a registration that has already been checked in.');
    }
    await _regs.doc(id).update({'status': 'cancelled'});

    await _events.doc(reg.eventId).update({
      'registeredCount': FieldValue.increment(-1),
    });

    final updated = await _regs.doc(id).get();
    return _regFrom(updated);
  }

  Future<Registration> checkIn(String identifier) async {
    QuerySnapshot? snap;
    snap = await _regs.where('qrCode', isEqualTo: identifier).limit(1).get();
    if (snap.docs.isEmpty) {
      snap = await _regs.where('ticketCode', isEqualTo: identifier).limit(1).get();
    }

    DocumentSnapshot? regDoc;
    if (snap.docs.isNotEmpty) {
      regDoc = snap.docs.first;
    } else {
      final directDoc = await _regs.doc(identifier).get();
      if (directDoc.exists) regDoc = directDoc;
    }

    if (regDoc == null) {
      throw Exception('Invalid QR Pass or Ticket Code. No matching registration found.');
    }

    final reg = _regFrom(regDoc);
    if (reg.status == RegistrationStatus.cancelled) {
      throw Exception('This ticket registration was previously cancelled.');
    }
    if (reg.status == RegistrationStatus.attended) {
      throw Exception('Duplicate check-in blocked. Attendee was already checked in earlier.');
    }

    await _regs.doc(regDoc.id).update({
      'status': 'attended',
      'attendedAt': DateTime.now().toIso8601String(),
    });

    final updatedDoc = await _regs.doc(regDoc.id).get();
    return _regFrom(updatedDoc);
  }


  Future<List<EventItem>> getFavoritesByUser(String userId) async {
    final snap = await _favs.where('userId', isEqualTo: userId).get();
    final eventIds = snap.docs.map((d) => d['eventId'] as String).toList();
    if (eventIds.isEmpty) return [];

    final events = <EventItem>[];
    for (int i = 0; i < eventIds.length; i += 10) {
      final chunk = eventIds.sublist(i, i + 10 > eventIds.length ? eventIds.length : i + 10);
      final evtSnap = await _events.where(FieldPath.documentId, whereIn: chunk).get();
      events.addAll(evtSnap.docs.map(_eventFrom));
    }
    return events;
  }

  Future<bool> isFavorite(String userId, String eventId) async {
    final snap = await _favs
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<bool> toggleFavorite(String userId, String eventId) async {
    final snap = await _favs
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      await snap.docs.first.reference.delete();
      return false;
    } else {
      final ref = _favs.doc();
      await ref.set({
        'id': ref.id,
        'userId': userId,
        'eventId': eventId,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return true;
    }
  }



  Future<List<Feedback>> getFeedbackByEvent(String eventId) async {
    final snap = await _feedback
        .where('eventId', isEqualTo: eventId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map(_fbFrom).toList();
  }

  Future<List<Feedback>> getFeedbackByUser(String userId) async {
    final snap = await _feedback.where('userId', isEqualTo: userId).get();
    return snap.docs.map(_fbFrom).toList();
  }

  Future<List<Feedback>> getAllFeedback() async {
    final snap = await _feedback.orderBy('createdAt', descending: true).get();
    return snap.docs.map(_fbFrom).toList();
  }

  Future<Feedback> submitFeedback(String userId, String eventId, int rating, String comment) async {
    if (rating < 1 || rating > 5) throw Exception('Rating must be between 1 and 5 stars.');

    final existSnap = await _feedback
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .limit(1)
        .get();
    if (existSnap.docs.isNotEmpty) {
      throw Exception('You have already submitted feedback for this event.');
    }

    final eventDoc = await _events.doc(eventId).get();
    if (!eventDoc.exists) throw Exception('Event not found.');
    final event = _eventFrom(eventDoc);

    final userDoc = await _users.doc(userId).get();
    if (!userDoc.exists) throw Exception('User not found.');
    final user = _userFrom(userDoc);

    final now = DateTime.now().toIso8601String();
    final ref = _feedback.doc();

    final newFb = Feedback(
      id: ref.id,
      eventId: eventId,
      eventTitle: event.title,
      userId: userId,
      userName: user.name,
      userAvatar: user.avatarUrl,
      rating: rating,
      comment: comment.trim(),
      createdAt: now,
    );

    await ref.set({...newFb.toJson(), 'id': ref.id});

    final preview = comment.length > 60 ? comment.substring(0, 60) : comment;
    final notifId = _genId('notif');
    await _notifs.doc(notifId).set({
      'id': notifId,
      'userId': event.organizerId,
      'type': 'feedback_request',
      'title': 'New Feedback Received',
      'message': '${user.name} rated "${event.title}" $rating stars: "$preview..."',
      'eventId': eventId,
      'isRead': false,
      'createdAt': now,
    });

    return newFb;
  }



  Future<List<AppNotification>> getNotificationsByUser(String userId) async {
    final snap = await _notifs
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map(_notifFrom).toList();
  }

  Future<int> getUnreadCount(String userId) async {
    final snap = await _notifs
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .count()
        .get();
    return snap.count ?? 0;
  }

  Future<void> markNotificationAsRead(String id) async {
    await _notifs.doc(id).update({'isRead': true});
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    final snap = await _notifs
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }


  Future<List<GalleryItem>> getGalleryByEvent(String eventId) async {
    final snap = await _gallery.where('eventId', isEqualTo: eventId).get();
    return snap.docs.map(_galleryFrom).toList();
  }


  Future<List<ContactMessage>> getAllContactMessages() async {
    final snap = await _contact.orderBy('createdAt', descending: true).get();
    return snap.docs.map(_contactFrom).toList();
  }

  Future<ContactMessage> submitContactMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final now = DateTime.now().toIso8601String();
    final ref = _contact.doc();

    final newMsg = ContactMessage(
      id: ref.id,
      name: name.trim(),
      email: email.trim(),
      subject: subject.trim(),
      message: message.trim(),
      isRead: false,
      createdAt: now,
    );

    await ref.set({...newMsg.toJson(), 'id': ref.id});

    // Notify admins
    final adminSnap = await _users.where('role', isEqualTo: 'admin').get();
    for (final adminDoc in adminSnap.docs) {
      final notifId = '${_genId('notif')}_${adminDoc.id}';
      await _notifs.doc(notifId).set({
        'id': notifId,
        'userId': adminDoc.id,
        'type': 'change',
        'title': 'New Support Message',
        'message': '${newMsg.name} sent: "${newMsg.subject}"',
        'isRead': false,
        'createdAt': now,
      });
    }

    return newMsg;
  }


  Future<List<AppUser>> getAllUsers() async {
    final snap = await _users.orderBy('createdAt', descending: true).get();
    return snap.docs.map(_userFrom).toList();
  }

  Future<AppUser> approveOrganizer(String id) async {
    await _users.doc(id).update({'role': 'organizer', 'isPendingOrganizer': false});

    final notifId = _genId('notif');
    await _notifs.doc(notifId).set({
      'id': notifId,
      'userId': id,
      'type': 'announcement',
      'title': 'Organizer Account Approved!',
      'message':
          'Congratulations! Your organizer privileges are now active. You can create and manage events.',
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    final doc = await _users.doc(id).get();
    return _userFrom(doc);
  }

  Future<AppUser> deactivateUser(String id) async {
    await _users.doc(id).update({'status': 'inactive'});
    final doc = await _users.doc(id).get();
    return _userFrom(doc);
  }

  Future<AppUser> activateUser(String id) async {
    await _users.doc(id).update({'status': 'active'});
    final doc = await _users.doc(id).get();
    return _userFrom(doc);
  }



  String _authMsg(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' => 'No account found with this email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' => 'Invalid email or password credentials.',
      'email-already-in-use' => 'An account with this email address already exists.',
      'weak-password' => 'Password must be at least 6 characters.',
      'too-many-requests' => 'Too many failed attempts. Please try again later.',
      'network-request-failed' => 'Network error. Please check your connection.',
      _ => e.message ?? 'Authentication failed. Please try again.',
    };
  }
}
