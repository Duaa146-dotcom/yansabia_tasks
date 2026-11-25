import 'package:flutter/material.dart';
import '../models/task_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Task Filter Chips matching Figma screenshot pixel-for-pixel
///
/// Features:
/// - 4 interactive filter pills: الكل, قيد التنفيذ, مكتملة, لم تبدأ
/// - Selected state: Solid dark forest green pill (#0F6848) with white text & translucent count badge
/// - Unselected state: Crisp white background, subtle border, with status-colored count badges
class TaskFilterChips extends StatelessWidget {
  final TaskStatus selectedStatus;
  final ValueChanged<TaskStatus> onStatusChanged;
  final int totalCount;
  final int inProgressCount;
  final int completedCount;
  final int notStartedCount;

  const TaskFilterChips({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.totalCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.notStartedCount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildChip(
            status: TaskStatus.all,
            label: 'الكل',
            count: totalCount,
            badgeBg: const Color(0xFFF1F5F5),
            badgeColor: AppColors.textPrimary,
          ),
          const SizedBox(width: 8),
          _buildChip(
            status: TaskStatus.inProgress,
            label: 'قيد التنفيذ',
            count: inProgressCount,
            badgeBg: const Color(0xFFFFEDD5),
            badgeColor: const Color(0xFFEA580C),
          ),
          const SizedBox(width: 8),
          _buildChip(
            status: TaskStatus.completed,
            label: 'مكتملة',
            count: completedCount,
            badgeBg: const Color(0xFFDCFCE7),
            badgeColor: const Color(0xFF16A34A),
          ),
          const SizedBox(width: 8),
          _buildChip(
            status: TaskStatus.notStarted,
            label: 'لم تبدأ',
            count: notStartedCount,
            badgeBg: const Color(0xFFF1F5F9),
            badgeColor: const Color(0xFF64748B),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required TaskStatus status,
    required String label,
    required int count,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    final isSelected = selectedStatus == status;

    return InkWell(
      onTap: () => onStatusChanged(status),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x280F6848),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.22) : badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : badgeColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
