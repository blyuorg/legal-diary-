import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/client_meeting_model.dart';
import '../services/calendar_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

class ClientMeetingProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;
  final _notifications = NotificationService();
  final _calendar = GoogleCalendarService();

  StreamSubscription<QuerySnapshot>? _sub;
  List<ClientMeeting> _all = [];
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;
  List<ClientMeeting> get all => _all;

  List<ClientMeeting> get upcoming => _all
      .where((m) => m.status == MeetingStatus.upcoming)
      .toList()
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  List<ClientMeeting> get today => _all
      .where((m) => m.status == MeetingStatus.today)
      .toList()
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  List<ClientMeeting> get completed => _all
      .where((m) => m.status == MeetingStatus.completed)
      .toList()
    ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

  void listen(String uid) {
    _sub?.cancel();
    _sub = _db
        .collection(AppConstants.colMeetings)
        .where('uid', isEqualTo: uid)
        .snapshots()
        .listen(
      (snap) {
        _all = snap.docs.map((d) => ClientMeeting.fromDoc(d)).toList();
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  /// Creates a meeting. When [syncCalendar] is true, attempts to create a
  /// real Google Calendar event with a Meet link. Falls back to a Jitsi link
  /// if the user cancels sign-in or any calendar error occurs.
  Future<bool> add(ClientMeeting draft, {bool syncCalendar = true}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      String meetLink = '';
      String calendarEventId = '';

      if (syncCalendar) {
        try {
          final result = await _calendar.createEvent(
            title: draft.title,
            description: draft.description,
            scheduledAt: draft.scheduledAt,
            clientName: draft.clientName,
            clientEmail: draft.clientEmail,
          );
          meetLink = result.meetLink;
          calendarEventId = result.calendarEventId;
        } on CalendarAuthException {
          // User cancelled Google Sign-In — fall back to Jitsi
          meetLink = MeetingLinkGenerator.generate();
        } catch (_) {
          meetLink = MeetingLinkGenerator.generate();
        }
      } else {
        meetLink = MeetingLinkGenerator.generate();
      }

      final withLink = draft.copyWith(
        meetLink: meetLink,
        calendarEventId: calendarEventId,
        createdAt: DateTime.now(),
        isCompleted: false,
      );
      final ref = await _db
          .collection(AppConstants.colMeetings)
          .add(withLink.toMap());
      await _scheduleReminder(withLink.copyWith(id: ref.id));
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Updates a meeting. If it has a linked Google Calendar event, that event
  /// is updated too (date, title, attendees).
  Future<bool> update(ClientMeeting meeting) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _notifications.cancelMeetingReminder(meeting.id);

      if (meeting.calendarEventId.isNotEmpty) {
        try {
          await _calendar.updateEvent(
            calendarEventId: meeting.calendarEventId,
            title: meeting.title,
            description: meeting.description,
            scheduledAt: meeting.scheduledAt,
            clientName: meeting.clientName,
            clientEmail: meeting.clientEmail,
          );
        } catch (_) {
          // Non-fatal: Firestore update still proceeds
        }
      }

      await _db
          .collection(AppConstants.colMeetings)
          .doc(meeting.id)
          .update(meeting.toMap());
      await _scheduleReminder(meeting);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> markCompleted(String id, {required bool completed}) async {
    try {
      await _db
          .collection(AppConstants.colMeetings)
          .doc(id)
          .update({'isCompleted': completed});
      if (completed) await _notifications.cancelMeetingReminder(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Deletes a meeting and its linked Google Calendar event (if any).
  Future<bool> delete(ClientMeeting meeting) async {
    try {
      await _notifications.cancelMeetingReminder(meeting.id);

      if (meeting.calendarEventId.isNotEmpty) {
        try {
          await _calendar.deleteEvent(meeting.calendarEventId);
        } catch (_) {
          // Non-fatal: Firestore delete still proceeds
        }
      }

      await _db
          .collection(AppConstants.colMeetings)
          .doc(meeting.id)
          .delete();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> _scheduleReminder(ClientMeeting m) => _notifications
      .scheduleMeetingReminder(
        meetingId: m.id,
        title: m.title,
        clientName: m.clientName,
        scheduledAt: m.scheduledAt,
        reminderMinutes: m.reminderMinutes,
      );

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
