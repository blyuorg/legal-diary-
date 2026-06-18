class AppConstants {
  static const List<String> caseTypes = [
    'Civil',
    'Criminal',
    'Family',
    'Corporate',
    'Property',
    'Labour',
    'Tax',
    'Other',
  ];

  static const List<String> caseStages = [
    'Case Filed',
    'Hearing Started',
    'Evidence Stage',
    'Final Argument',
    'Case Closed',
  ];

  static const List<String> documentStatuses = [
    'Pending',
    'Submitted',
    'Verified',
  ];

  static const String colUsers = 'users';
  static const String colClients = 'clients';
  static const String colCases = 'cases';
  static const String colHearings = 'hearings';
  static const String colDocuments = 'documents';
  static const String colMeetings = 'meetings';

  static const int notificationChannelId = 1;
  static const String notificationChannelName = 'Court Reminders';
  static const String notificationChannelDesc = 'Reminders for upcoming court hearings';
}
