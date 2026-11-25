import 'package:flutter/material.dart';
import '../models/task_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Reusable Task Status Filter Bar (الكل, قيد التنفيذ, مكتملة, لم تبدأ)
class StatusFilterBar extends StatelessWidget {
  final TaskStatus selectedStatus;
  final ValueChanged<TaskStatus> onStatusChanged;
  final Map<TaskStatus, int>? statusCounts;

  const StatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
    this.statusCounts,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = [
      TaskStatus.all,
      TaskStatus.inProgress,
      TaskStatus.completed,
      TaskStatus.notStarted,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: statuses.map((status) {
          final isSelected = selectedStatus == status;
          final count = statusCounts?[status];

          return Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    status.arabicLabel,
                    style: AppTypography.labelLarge.copyWith(
                      color: isSelected ? AppColors.textOnPrimary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: AppTypography.labelSmall.copyWith(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (_) => onStatusChanged(status),
            ),
          );
        }).toList(),
      ),
    );
  }
}
