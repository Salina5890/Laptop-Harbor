library;

enum UserRole { attendee, organizer, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.attendee => 'attendee',
        UserRole.organizer => 'organizer',
        UserRole.admin => 'admin',
      };

  static UserRole fromString(String v) => switch (v) {
        'organizer' => UserRole.organizer,
        'admin' => UserRole.admin,
        _ => UserRole.attendee,
      };
}

enum UserStatus { active, inactive }

extension UserStatusX on UserStatus {
  String get label => this == UserStatus.active ? 'active' : 'inactive';
  static UserStatus fromString(String v) =>
      v == 'inactive' ? UserStatus.inactive : UserStatus.active;
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? bio;
  final UserRole role;
  final bool isPendingOrganizer;
  final bool profileCompleted;
  final UserStatus status;
  final String? avatarUrl;
  final String createdAt;
  final bool isGuest;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.bio,
    required this.role,
    this.isPendingOrganizer = false,
    this.profileCompleted = true,
    this.status = UserStatus.active,
    this.avatarUrl,
    required this.createdAt,
    this.isGuest = false,
  });

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? bio,
    UserRole? role,
    bool? isPendingOrganizer,
    bool? profileCompleted,
    UserStatus? status,
    String? avatarUrl,
    String? createdAt,
    bool? isGuest,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      role: role ?? this.role,
      isPendingOrganizer: isPendingOrganizer ?? this.isPendingOrganizer,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      status: status ?? this.status,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'bio': bio,
        'role': role.label,
        'isPendingOrganizer': isPendingOrganizer,
        'profileCompleted': profileCompleted,
        'status': status.label,
        'avatarUrl': avatarUrl,
        'createdAt': createdAt,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        phone: j['phone'],
        bio: j['bio'],
        role: UserRoleX.fromString(j['role'] ?? 'attendee'),
        isPendingOrganizer: j['isPendingOrganizer'] ?? false,
        profileCompleted: j['profileCompleted'] ?? true,
        status: UserStatusX.fromString(j['status'] ?? 'active'),
        avatarUrl: j['avatarUrl'],
        createdAt: j['createdAt'],
      );
}

enum EventStatus { pending, approved, rejected, cancelled, completed }

extension EventStatusX on EventStatus {
  String get label => name;
  static EventStatus fromString(String v) =>
      EventStatus.values.firstWhere((e) => e.name == v, orElse: () => EventStatus.pending);
}

const List<String> eventCategories = [
  'Technology',
  'Design & Arts',
  'Business',
  'Music & Nightlife',
  'Health & Wellness',
  'Culinary',
  'Community',
];

class EventItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String date; // YYYY-MM-DD
  final String time; // e.g. 06:30 PM
  final String? endTime;
  final String location;
  final String venueName;
  final int capacity;
  final int registeredCount;
  final double price;
  final String imageUrl;
  final String? rules;
  final String contactEmail;
  final String? contactPhone;
  final String organizerId;
  final String organizerName;
  final EventStatus status;
  final String? rejectionReason;
  final String? cancellationReason;
  final String createdAt;
  final bool isFeatured;

  EventItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.date,
    required this.time,
    this.endTime,
    required this.location,
    required this.venueName,
    required this.capacity,
    this.registeredCount = 0,
    this.price = 0,
    required this.imageUrl,
    this.rules,
    required this.contactEmail,
    this.contactPhone,
    required this.organizerId,
    required this.organizerName,
    this.status = EventStatus.pending,
    this.rejectionReason,
    this.cancellationReason,
    required this.createdAt,
    this.isFeatured = false,
  });

  EventItem copyWith({
    String? title,
    String? description,
    String? category,
    String? date,
    String? time,
    String? endTime,
    String? location,
    String? venueName,
    int? capacity,
    int? registeredCount,
    double? price,
    String? imageUrl,
    String? rules,
    String? contactEmail,
    String? contactPhone,
    EventStatus? status,
    String? rejectionReason,
    String? cancellationReason,
    bool clearRejectionReason = false,
    bool? isFeatured,
  }) {
    return EventItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      venueName: venueName ?? this.venueName,
      capacity: capacity ?? this.capacity,
      registeredCount: registeredCount ?? this.registeredCount,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      rules: rules ?? this.rules,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      organizerId: organizerId,
      organizerName: organizerName,
      status: status ?? this.status,
      rejectionReason: clearRejectionReason ? null : (rejectionReason ?? this.rejectionReason),
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'date': date,
        'time': time,
        'endTime': endTime,
        'location': location,
        'venueName': venueName,
        'capacity': capacity,
        'registeredCount': registeredCount,
        'price': price,
        'imageUrl': imageUrl,
        'rules': rules,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        'organizerId': organizerId,
        'organizerName': organizerName,
        'status': status.label,
        'rejectionReason': rejectionReason,
        'cancellationReason': cancellationReason,
        'createdAt': createdAt,
        'isFeatured': isFeatured,
      };

  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
        id: j['id'],
        title: j['title'],
        description: j['description'],
        category: j['category'],
        date: j['date'],
        time: j['time'],
        endTime: j['endTime'],
        location: j['location'],
        venueName: j['venueName'],
        capacity: j['capacity'],
        registeredCount: j['registeredCount'] ?? 0,
        price: (j['price'] ?? 0).toDouble(),
        imageUrl: j['imageUrl'],
        rules: j['rules'],
        contactEmail: j['contactEmail'],
        contactPhone: j['contactPhone'],
        organizerId: j['organizerId'],
        organizerName: j['organizerName'],
        status: EventStatusX.fromString(j['status'] ?? 'pending'),
        rejectionReason: j['rejectionReason'],
        cancellationReason: j['cancellationReason'],
        createdAt: j['createdAt'],
        isFeatured: j['isFeatured'] ?? false,
      );
}

enum RegistrationStatus { pending, confirmed, rejected, cancelled, attended }

extension RegistrationStatusX on RegistrationStatus {
  String get label => name;
  static RegistrationStatus fromString(String v) => RegistrationStatus.values
      .firstWhere((e) => e.name == v, orElse: () => RegistrationStatus.pending);
}

class Registration {
  final String id;
  final String eventId;
  final String eventTitle;
  final String eventCategory;
  final String eventDate;
  final String eventTime;
  final String eventLocation;
  final String eventVenueName;
  final String eventImageUrl;
  final String userId;
  final String userName;
  final String userEmail;
  final String? userPhone;
  final String? about;
  final String? education;
  final String? experience;
  final String? whyAttending;
  final String? city;
  final int? age;
  final String? budget;
  final String qrCode;
  final String ticketCode;
  final RegistrationStatus status;
  final String registeredAt;
  final String? attendedAt;

  Registration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventCategory,
    required this.eventDate,
    required this.eventTime,
    required this.eventLocation,
    required this.eventVenueName,
    required this.eventImageUrl,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.userPhone,
    this.about,
    this.education,
    this.experience,
    this.whyAttending,
    this.city,
    this.age,
    this.budget,
    required this.qrCode,
    required this.ticketCode,
    this.status = RegistrationStatus.pending,
    required this.registeredAt,
    this.attendedAt,
  });

  Registration copyWith({RegistrationStatus? status, String? attendedAt}) => Registration(
        id: id,
        eventId: eventId,
        eventTitle: eventTitle,
        eventCategory: eventCategory,
        eventDate: eventDate,
        eventTime: eventTime,
        eventLocation: eventLocation,
        eventVenueName: eventVenueName,
        eventImageUrl: eventImageUrl,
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
        qrCode: qrCode,
        ticketCode: ticketCode,
        status: status ?? this.status,
        registeredAt: registeredAt,
        attendedAt: attendedAt ?? this.attendedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'eventCategory': eventCategory,
        'eventDate': eventDate,
        'eventTime': eventTime,
        'eventLocation': eventLocation,
        'eventVenueName': eventVenueName,
        'eventImageUrl': eventImageUrl,
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'userPhone': userPhone,
        'about': about,
        'education': education,
        'experience': experience,
        'whyAttending': whyAttending,
        'city': city,
        'age': age,
        'budget': budget,
        'qrCode': qrCode,
        'ticketCode': ticketCode,
        'status': status.label,
        'registeredAt': registeredAt,
        'attendedAt': attendedAt,
      };

  factory Registration.fromJson(Map<String, dynamic> j) => Registration(
        id: j['id'],
        eventId: j['eventId'],
        eventTitle: j['eventTitle'],
        eventCategory: j['eventCategory'],
        eventDate: j['eventDate'],
        eventTime: j['eventTime'],
        eventLocation: j['eventLocation'],
        eventVenueName: j['eventVenueName'],
        eventImageUrl: j['eventImageUrl'],
        userId: j['userId'],
        userName: j['userName'],
        userEmail: j['userEmail'],
        userPhone: j['userPhone'],
        about: j['about'],
        education: j['education'],
        experience: j['experience'],
        whyAttending: j['whyAttending'],
        city: j['city'],
        age: j['age'],
        budget: j['budget'],
        qrCode: j['qrCode'],
        ticketCode: j['ticketCode'],
        status: RegistrationStatusX.fromString(j['status'] ?? 'pending'),
        registeredAt: j['registeredAt'],
        attendedAt: j['attendedAt'],
      );
}

class Feedback {
  final String id;
  final String eventId;
  final String eventTitle;
  final String userId;
  final String userName;
  final String? userAvatar;
  final int rating;
  final String comment;
  final String createdAt;

  Feedback({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt,
      };

  factory Feedback.fromJson(Map<String, dynamic> j) => Feedback(
        id: j['id'],
        eventId: j['eventId'],
        eventTitle: j['eventTitle'],
        userId: j['userId'],
        userName: j['userName'],
        userAvatar: j['userAvatar'],
        rating: j['rating'],
        comment: j['comment'],
        createdAt: j['createdAt'],
      );
}

class Favorite {
  final String id;
  final String userId;
  final String eventId;
  final String createdAt;

  Favorite({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'userId': userId, 'eventId': eventId, 'createdAt': createdAt};

  factory Favorite.fromJson(Map<String, dynamic> j) => Favorite(
        id: j['id'],
        userId: j['userId'],
        eventId: j['eventId'],
        createdAt: j['createdAt'],
      );
}

enum NotificationType { confirmation, reminder, change, cancellation, announcement, feedbackRequest }

extension NotificationTypeX on NotificationType {
  String get label => switch (this) {
        NotificationType.confirmation => 'confirmation',
        NotificationType.reminder => 'reminder',
        NotificationType.change => 'change',
        NotificationType.cancellation => 'cancellation',
        NotificationType.announcement => 'announcement',
        NotificationType.feedbackRequest => 'feedback_request',
      };

  static NotificationType fromString(String v) => switch (v) {
        'reminder' => NotificationType.reminder,
        'change' => NotificationType.change,
        'cancellation' => NotificationType.cancellation,
        'announcement' => NotificationType.announcement,
        'feedback_request' => NotificationType.feedbackRequest,
        _ => NotificationType.confirmation,
      };
}

class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final String? eventId;
  final bool isRead;
  final String createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.eventId,
    this.isRead = false,
    required this.createdAt,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        userId: userId,
        type: type,
        title: title,
        message: message,
        eventId: eventId,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type.label,
        'title': title,
        'message': message,
        'eventId': eventId,
        'isRead': isRead,
        'createdAt': createdAt,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'],
        userId: j['userId'],
        type: NotificationTypeX.fromString(j['type'] ?? 'confirmation'),
        title: j['title'],
        message: j['message'],
        eventId: j['eventId'],
        isRead: j['isRead'] ?? false,
        createdAt: j['createdAt'],
      );
}

class GalleryItem {
  final String id;
  final String eventId;
  final String eventTitle;
  final String imageUrl;
  final String caption;
  final String uploadedByUserId;
  final String uploadedByName;
  final String createdAt;

  GalleryItem({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.imageUrl,
    required this.caption,
    required this.uploadedByUserId,
    required this.uploadedByName,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'imageUrl': imageUrl,
        'caption': caption,
        'uploadedByUserId': uploadedByUserId,
        'uploadedByName': uploadedByName,
        'createdAt': createdAt,
      };

  factory GalleryItem.fromJson(Map<String, dynamic> j) => GalleryItem(
        id: j['id'],
        eventId: j['eventId'],
        eventTitle: j['eventTitle'],
        imageUrl: j['imageUrl'],
        caption: j['caption'],
        uploadedByUserId: j['uploadedByUserId'],
        uploadedByName: j['uploadedByName'],
        createdAt: j['createdAt'],
      );
}

class ContactMessage {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final bool isRead;
  final String createdAt;

  ContactMessage({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
        'isRead': isRead,
        'createdAt': createdAt,
      };

  factory ContactMessage.fromJson(Map<String, dynamic> j) => ContactMessage(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        subject: j['subject'],
        message: j['message'],
        isRead: j['isRead'] ?? false,
        createdAt: j['createdAt'],
      );
}
