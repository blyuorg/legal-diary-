import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_theme.dart';
import 'constants.dart';

String formatDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);

String formatDateTime(DateTime date) => DateFormat('dd MMM yyyy, hh:mm a').format(date);

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1048576).toStringAsFixed(1)} MB';
}

Color hearingStatusColor(DateTime hearingDate, bool isCompleted) {
  if (isCompleted) return AppTheme.statusGreen;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(hearingDate.year, hearingDate.month, hearingDate.day);
  final diff = date.difference(today).inDays;
  if (diff == 0) return AppTheme.statusRed;
  if (diff == 1) return AppTheme.statusOrange;
  return AppTheme.statusBlue;
}

String hearingStatusLabel(DateTime hearingDate, bool isCompleted) {
  if (isCompleted) return 'Completed';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(hearingDate.year, hearingDate.month, hearingDate.day);
  final diff = date.difference(today).inDays;
  if (diff == 0) return 'TODAY';
  if (diff == 1) return 'Tomorrow';
  if (diff < 0) return 'Overdue';
  return 'In $diff days';
}

Color documentStatusColor(String status) {
  switch (status) {
    case 'Verified':
      return AppTheme.statusGreen;
    case 'Submitted':
      return AppTheme.statusBlue;
    default:
      return AppTheme.statusOrange;
  }
}

int stageIndex(String stage) => AppConstants.caseStages.indexOf(stage);

void showSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? AppTheme.error : AppTheme.statusGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.all(12),
    ),
  );
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
  String confirmLabel = 'Delete',
  Color confirmColor = AppTheme.error,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(content),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(foregroundColor: confirmColor),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
