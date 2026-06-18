import 'package:flutter/material.dart';
import '../models/case_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class CaseProgressWidget extends StatelessWidget {
  final CaseModel caseModel;
  final ValueChanged<String> onStageSelected;

  const CaseProgressWidget({
    super.key,
    required this.caseModel,
    required this.onStageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final stages = AppConstants.caseStages;
    final currentIndex = stages.indexOf(caseModel.currentStage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Case Progress',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                caseModel.currentStage,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (currentIndex + 1) / stages.length,
            backgroundColor: AppTheme.divider,
            color: AppTheme.primary,
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(stages.length, (i) {
              final isActive = i <= currentIndex;
              final isCurrent = i == currentIndex;
              return GestureDetector(
                onTap: () => onStageSelected(stages[i]),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppTheme.primary
                          : isActive
                              ? AppTheme.primary.withOpacity(0.15)
                              : AppTheme.divider.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: isCurrent
                          ? null
                          : Border.all(
                              color: isActive ? AppTheme.primary.withOpacity(0.4) : Colors.transparent,
                            ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 14,
                          color: isCurrent
                              ? Colors.white
                              : isActive
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          stages[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isCurrent
                                ? Colors.white
                                : isActive
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
