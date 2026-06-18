import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'court_reminders',
        'Court Reminders',
        description: 'Reminders for upcoming court hearings',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'meeting_reminders',
        'Meeting Reminders',
        description: 'Reminders for upcoming client meetings',
        importance: Importance.high,
      ),
    );
  }

  // ── Hearing reminders ─────────────────────────────────────────────────────

  Future<void> scheduleHearingReminder({
    required String hearingId,
    required String clientName,
    required String purpose,
    required DateTime hearingDate,
  }) async {
    final reminderDate = hearingDate.subtract(const Duration(days: 1));
    final scheduledDate = DateTime(
      reminderDate.year,
      reminderDate.month,
      reminderDate.day,
      9,
      0,
    );

    if (scheduledDate.isBefore(DateTime.now())) return;

    final id = hearingId.hashCode.abs() % 2147483647;

    await _plugin.zonedSchedule(
      id,
      'Court Hearing Tomorrow',
      '$clientName — $purpose',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'court_reminders',
          'Court Reminders',
          channelDescription: 'Reminders for upcoming court hearings',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder(String hearingId) async {
    final id = hearingId.hashCode.abs() % 2147483647;
    await _plugin.cancel(id);
  }

  // ── Meeting reminders ─────────────────────────────────────────────────────

  Future<void> scheduleMeetingReminder({
    required String meetingId,
    required String title,
    required String clientName,
    required DateTime scheduledAt,
    required int reminderMinutes,
  }) async {
    final reminderTime =
        scheduledAt.subtract(Duration(minutes: reminderMinutes));
    if (reminderTime.isBefore(DateTime.now())) return;

    // XOR with a prime to avoid collisions with hearing notification IDs
    final id = (meetingId.hashCode ^ 0x2F6A2FB5).abs() % 2147483647;

    final label = reminderMinutes >= 60
        ? '${reminderMinutes ~/ 60} hour'
        : '$reminderMinutes minutes';

    await _plugin.zonedSchedule(
      id,
      'Meeting in $label',
      '$title — $clientName',
      tz.TZDateTime.from(reminderTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'meeting_reminders',
          'Meeting Reminders',
          channelDescription: 'Reminders for upcoming client meetings',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelMeetingReminder(String meetingId) async {
    final id = (meetingId.hashCode ^ 0x2F6A2FB5).abs() % 2147483647;
    await _plugin.cancel(id);
  }
}
