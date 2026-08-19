import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import '../data/models/models.dart';
import 'data_service.dart';
import 'xlsx_builder.dart';


class ExportService {
  ExportService._();


  static Future<Uint8List> buildOrganizerWorkbook(String organizerId) async {
    final events = await DataService.instance.getEventsByOrganizer(organizerId);
    final eventIds = events.map((e) => e.id).toSet();
    final allRegs = await DataService.instance.getAllRegistrations();
    final regs = allRegs.where((r) => eventIds.contains(r.eventId)).toList();
    final allFeedback = await DataService.instance.getAllFeedback();
    final feedback = allFeedback.where((f) => eventIds.contains(f.eventId)).toList();

    final eventsSheet = XlsxSheet(
      name: 'Events',
      headers: const ['Event ID', 'Title', 'Category', 'Status', 'Date', 'Time', 'End Time', 'Venue', 'Location', 'Capacity', 'Registered', 'Price', 'Contact Email', 'Contact Phone', 'Rejection Reason', 'Cancellation Reason', 'Created At'],
      rows: [
        for (final e in events)
          [e.id, e.title, e.category, e.status.label, e.date, e.time, e.endTime ?? '', e.venueName, e.location, '${e.capacity}', '${e.registeredCount}', e.price.toStringAsFixed(2), e.contactEmail, e.contactPhone ?? '', e.rejectionReason ?? '', e.cancellationReason ?? '', e.createdAt],
      ],
    );

    final regsSheet = XlsxSheet(
      name: 'Registrations',
      headers: const ['Registration ID', 'Event', 'Attendee Name', 'Email', 'Phone', 'Status', 'Ticket Code', 'QR Code', 'Registered At', 'Attended At'],
      rows: [
        for (final r in regs)
          [r.id, r.eventTitle, r.userName, r.userEmail, r.userPhone ?? '', r.status.label, r.ticketCode, r.qrCode, r.registeredAt, r.attendedAt ?? ''],
      ],
    );

    final feedbackSheet = XlsxSheet(
      name: 'Feedback',
      headers: const ['Event', 'Attendee', 'Rating', 'Comment', 'Submitted At'],
      rows: [
        for (final f in feedback) [f.eventTitle, f.userName, '${f.rating}', f.comment, f.createdAt],
      ],
    );

    return XlsxBuilder.build([eventsSheet, regsSheet, feedbackSheet]);
  }

  static Future<Uint8List> buildAdminWorkbook() async {
    final users = await DataService.instance.getAllUsers();
    final events = await DataService.instance.getAllEvents();
    final regs = await DataService.instance.getAllRegistrations();
    final feedback = await DataService.instance.getAllFeedback();
    final contacts = await DataService.instance.getAllContactMessages();

    final usersSheet = XlsxSheet(
      name: 'Users',
      headers: const ['User ID', 'Name', 'Email', 'Phone', 'Role', 'Status', 'Pending Organizer', 'Profile Completed', 'Bio', 'Created At'],
      rows: [
        for (final u in users)
          [u.id, u.name, u.email, u.phone ?? '', u.role.label, u.status.label, u.isPendingOrganizer ? 'Yes' : 'No', u.profileCompleted ? 'Yes' : 'No', u.bio ?? '', u.createdAt],
      ],
    );

    final eventsSheet = XlsxSheet(
      name: 'Events',
      headers: const ['Event ID', 'Title', 'Category', 'Status', 'Date', 'Time', 'End Time', 'Venue', 'Location', 'Capacity', 'Registered', 'Price', 'Organizer ID', 'Organizer', 'Contact Email', 'Contact Phone', 'Rejection Reason', 'Cancellation Reason', 'Featured', 'Created At'],
      rows: [
        for (final e in events)
          [e.id, e.title, e.category, e.status.label, e.date, e.time, e.endTime ?? '', e.venueName, e.location, '${e.capacity}', '${e.registeredCount}', e.price.toStringAsFixed(2), e.organizerId, e.organizerName, e.contactEmail, e.contactPhone ?? '', e.rejectionReason ?? '', e.cancellationReason ?? '', e.isFeatured ? 'Yes' : 'No', e.createdAt],
      ],
    );

    final regsSheet = XlsxSheet(
      name: 'Registrations',
      headers: const ['Registration ID', 'Event', 'Attendee', 'Email', 'Phone', 'Status', 'Ticket Code', 'QR Code', 'Registered At', 'Attended At'],
      rows: [
        for (final r in regs)
          [r.id, r.eventTitle, r.userName, r.userEmail, r.userPhone ?? '', r.status.label, r.ticketCode, r.qrCode, r.registeredAt, r.attendedAt ?? ''],
      ],
    );

    final feedbackSheet = XlsxSheet(
      name: 'Feedback',
      headers: const ['Event', 'Attendee', 'Rating', 'Comment', 'Submitted At'],
      rows: [
        for (final f in feedback) [f.eventTitle, f.userName, '${f.rating}', f.comment, f.createdAt],
      ],
    );

    final contactsSheet = XlsxSheet(
      name: 'Contact Messages',
      headers: const ['Name', 'Email', 'Subject', 'Message', 'Read', 'Submitted At'],
      rows: [
        for (final c in contacts) [c.name, c.email, c.subject, c.message, c.isRead ? 'Yes' : 'No', c.createdAt],
      ],
    );

    return XlsxBuilder.build([usersSheet, eventsSheet, regsSheet, feedbackSheet, contactsSheet]);
  }


  static Future<void> shareWorkbook(Uint8List bytes, String filenamePrefix) async {
    final stamp = DateTime.now().toIso8601String().split('.').first.replaceAll(RegExp(r'[:T]'), '-');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            name: '$filenamePrefix-$stamp.xlsx',
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        subject: 'EventEase Data Export',
      ),
    );
  }
}
