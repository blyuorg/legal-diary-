import 'package:cloud_firestore/cloud_firestore.dart';

enum MeetingStatus { upcoming, today, completed }

extension MeetingStatusX on MeetingStatus {
  String get label {
    switch (this) {
      case MeetingStatus.upcoming:
        return 'UPCOMING';
      case MeetingStatus.today:
        return 'TODAY';
      case MeetingStatus.completed:
        return 'COMPLETED';
    }
  }
}

class ClientMeeting {
  final String id;
  final String uid;
  final String title;
  final String description;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final DateTime scheduledAt;
  final int reminderMinutes;
  final String meetLink;
  final bool isCompleted;
  final DateTime createdAt;
  // Non-empty when this meeting is backed by a real Google Calendar event.
  final String calendarEventId;

  const ClientMeeting({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.clientName,
    required this.clientPhone,
    required this.clientEmail,
    required this.scheduledAt,
    required this.reminderMinutes,
    required this.meetLink,
    required this.isCompleted,
    required this.createdAt,
    this.calendarEventId = '',
  });

  MeetingStatus get status {
    if (isCompleted) return MeetingStatus.completed;
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final meetDay = DateTime(
        scheduledAt.year, scheduledAt.month, scheduledAt.day);
    if (meetDay == todayDate) return MeetingStatus.today;
    if (scheduledAt.isAfter(now)) return MeetingStatus.upcoming;
    return MeetingStatus.completed;
  }

  factory ClientMeeting.blank(String uid) => ClientMeeting(
        id: '',
        uid: uid,
        title: '',
        description: '',
        clientName: '',
        clientPhone: '',
        clientEmail: '',
        scheduledAt: DateTime.now().add(const Duration(hours: 1)),
        reminderMinutes: 30,
        meetLink: '',
        isCompleted: false,
        createdAt: DateTime.now(),
        calendarEventId: '',
      );

  factory ClientMeeting.fromMap(Map<String, dynamic> m, String docId) =>
      ClientMeeting(
        id: docId,
        uid: m['uid'] as String? ?? '',
        title: m['title'] as String? ?? '',
        description: m['description'] as String? ?? '',
        clientName: m['clientName'] as String? ?? '',
        clientPhone: m['clientPhone'] as String? ?? '',
        clientEmail: m['clientEmail'] as String? ?? '',
        scheduledAt:
            (m['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        reminderMinutes: (m['reminderMinutes'] as num?)?.toInt() ?? 30,
        meetLink: m['meetLink'] as String? ?? '',
        isCompleted: m['isCompleted'] as bool? ?? false,
        createdAt:
            (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        calendarEventId: m['calendarEventId'] as String? ?? '',
      );

  factory ClientMeeting.fromDoc(DocumentSnapshot doc) =>
      ClientMeeting.fromMap(doc.data() as Map<String, dynamic>, doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'title': title,
        'description': description,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'clientEmail': clientEmail,
        'scheduledAt': Timestamp.fromDate(scheduledAt),
        'reminderMinutes': reminderMinutes,
        'meetLink': meetLink,
        'isCompleted': isCompleted,
        'createdAt': Timestamp.fromDate(createdAt),
        'calendarEventId': calendarEventId,
      };

  ClientMeeting copyWith({
    String? id,
    String? uid,
    String? title,
    String? description,
    String? clientName,
    String? clientPhone,
    String? clientEmail,
    DateTime? scheduledAt,
    int? reminderMinutes,
    String? meetLink,
    bool? isCompleted,
    DateTime? createdAt,
    String? calendarEventId,
  }) =>
      ClientMeeting(
        id: id ?? this.id,
        uid: uid ?? this.uid,
        title: title ?? this.title,
        description: description ?? this.description,
        clientName: clientName ?? this.clientName,
        clientPhone: clientPhone ?? this.clientPhone,
        clientEmail: clientEmail ?? this.clientEmail,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        meetLink: meetLink ?? this.meetLink,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt ?? this.createdAt,
        calendarEventId: calendarEventId ?? this.calendarEventId,
      );
}
