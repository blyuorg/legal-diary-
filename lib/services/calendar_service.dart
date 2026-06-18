import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:uuid/uuid.dart';

/// Fallback when Google Calendar sign-in is unavailable.
/// Generates a free Jitsi Meet room — no API key required.
class MeetingLinkGenerator {
  static String generate() {
    final raw = const Uuid().v4().replaceAll('-', '').substring(0, 10);
    return 'https://meet.jit.si/LegalDiary-${raw.substring(0, 5)}-${raw.substring(5, 10)}';
  }
}

/// Thrown when the user cancels Google Sign-In during calendar event creation.
class CalendarAuthException implements Exception {
  const CalendarAuthException();
}

/// Manages Google Calendar events with auto-generated Google Meet links.
///
/// Uses the minimal `calendar.events` scope.
/// Call [createEvent] when scheduling a meeting; Google will automatically
/// send an email invitation to the client if [clientEmail] is provided.
class GoogleCalendarService {
  // Separate GoogleSignIn instance from Firebase auth — requests calendar scope.
  final _gsi = GoogleSignIn(
    scopes: [gcal.CalendarApi.calendarEventsScope],
  );

  Future<gcal.CalendarApi?> _api() async {
    try {
      var account = await _gsi.signInSilently();
      account ??= await _gsi.signIn();
      if (account == null) return null;
      final client = await _gsi.authenticatedClient();
      return client == null ? null : gcal.CalendarApi(client);
    } catch (_) {
      return null;
    }
  }

  /// Creates a Google Calendar event with an auto-generated Meet link.
  ///
  /// If [clientEmail] is provided, Google automatically emails the invite.
  /// Returns (meetLink, calendarEventId).
  /// Throws [CalendarAuthException] when sign-in is cancelled.
  Future<({String meetLink, String calendarEventId})> createEvent({
    required String title,
    required String description,
    required DateTime scheduledAt,
    required String clientName,
    required String clientEmail,
  }) async {
    final api = await _api();
    if (api == null) throw const CalendarAuthException();

    final endTime = scheduledAt.add(const Duration(hours: 1));

    final event = gcal.Event(
      summary: title,
      description: description.isEmpty ? null : description,
      start: gcal.EventDateTime(dateTime: scheduledAt.toUtc()),
      end: gcal.EventDateTime(dateTime: endTime.toUtc()),
      attendees: clientEmail.isNotEmpty
          ? [gcal.EventAttendee(email: clientEmail, displayName: clientName)]
          : null,
      conferenceData: gcal.ConferenceData(
        createRequest: gcal.CreateConferenceRequest(
          requestId: const Uuid().v4(),
          conferenceSolutionKey:
              gcal.ConferenceSolutionKey(type: 'hangoutsMeet'),
        ),
      ),
    );

    final created = await api.events.insert(
      event,
      'primary',
      conferenceDataVersion: 1,
      sendUpdates: clientEmail.isNotEmpty ? 'all' : 'none',
    );

    final meetLink = created.conferenceData?.entryPoints
            ?.where((e) => e.entryPointType == 'video')
            .map((e) => e.uri ?? '')
            .firstOrNull ??
        '';

    return (meetLink: meetLink, calendarEventId: created.id ?? '');
  }

  /// Updates the calendar event time/details and re-notifies attendees.
  Future<void> updateEvent({
    required String calendarEventId,
    required String title,
    required String description,
    required DateTime scheduledAt,
    required String clientName,
    required String clientEmail,
  }) async {
    if (calendarEventId.isEmpty) return;
    final api = await _api();
    if (api == null) return;

    final endTime = scheduledAt.add(const Duration(hours: 1));
    final event = gcal.Event(
      summary: title,
      description: description.isEmpty ? null : description,
      start: gcal.EventDateTime(dateTime: scheduledAt.toUtc()),
      end: gcal.EventDateTime(dateTime: endTime.toUtc()),
      attendees: clientEmail.isNotEmpty
          ? [gcal.EventAttendee(email: clientEmail, displayName: clientName)]
          : null,
    );

    await api.events.update(
      event,
      'primary',
      calendarEventId,
      sendUpdates: clientEmail.isNotEmpty ? 'all' : 'none',
    );
  }

  /// Deletes the calendar event. Silent no-op if already deleted.
  Future<void> deleteEvent(String calendarEventId) async {
    if (calendarEventId.isEmpty) return;
    try {
      final api = await _api();
      await api?.events.delete('primary', calendarEventId);
    } catch (_) {}
  }
}
