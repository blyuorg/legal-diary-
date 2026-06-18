import 'package:flutter/material.dart';
import '../models/hearing_model.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';

class HearingCard extends StatelessWidget {
  final HearingModel hearing;
  final VoidCallback onToggleComplete;
  final VoidCallback? onDelete;
  final bool showClient;

  const HearingCard({
    super.key,
    required this.hearing,
    required this.onToggleComplete,
    this.onDelete,
    this.showClient = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = hearingStatusColor(hearing.hearingDate, hearing.isCompleted);
    final label = hearingStatusLabel(hearing.hearingDate, hearing.isCompleted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 70,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hearing.purpose,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (showClient)
                    Text(
                      hearing.clientName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  Text(
                    '${formatDate(hearing.hearingDate)} • ${hearing.courtRoom}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                GestureDetector(
                  onTap: onToggleComplete,
                  child: Icon(
                    hearing.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: hearing.isCompleted ? AppTheme.statusGreen : Colors.grey,
                    size: 24,
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
