import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../models/task_status.dart';
import '../models/task_priority.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Task Card matching Figma screenshot pixel-for-pixel in Arabic RTL
///
/// Features:
/// - Right-edge colored vertical accent stripe (Burgundy for High, Green for Medium)
/// - Top Priority pill badge ("أولوية قصوى", "أولوية متوسطة")
/// - Bold task title & 2-line clean description
/// - Start date with clock icon (e.g. "اليوم، 08:30 ص")
/// - Interactive Status Dropdown Pill with downward arrow and dot
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final ValueChanged<TaskStatus>? onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onStatusChanged,
  });

  /// Format date matching Figma screenshot (e.g. "اليوم، 08:30 ص")
  String _formatStartDate(DateTime date) {
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday =
        yesterday.year == date.year &&
        yesterday.month == date.month &&
        yesterday.day == date.day;

    final timeString = DateFormat('hh:mm a', 'ar').format(date);

    if (isToday) {
      return 'اليوم، $timeString';
    } else if (isYesterday) {
      return 'أمس، $timeString';
    } else {
      return DateFormat('yyyy/MM/dd', 'ar').format(date);
    }
  }

  /// Right edge stripe color matching Figma screenshot
  Color _getRightEdgeAccent() {
    switch (task.priority) {
      case TaskPriority.high:
        return const Color(0xFF8B1D2C); // Burgundy accent
      case TaskPriority.medium:
        return const Color(0xFF0F6848); // Signature dark green accent
      case TaskPriority.low:
        return const Color(0xFF64748B); // Slate
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // In Arabic RTL, the first child in Row is on the RIGHT physical edge
              Container(width: 5.5, color: _getRightEdgeAccent()),

              // Main Card Body
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Row: Priority Badge
                          _buildPriorityBadge(task.priority),

                          const SizedBox(height: 10),

                          // Task Title
                          Text(
                            task.title,
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: task.isCompleted
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              height: 1.35,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          if (task.description != null &&
                              task.description!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            // 2-Line Task Description
                            Text(
                              task.description!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                height: 1.45,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],

                          const SizedBox(height: 14),

                          // Bottom Row: Formatted Date & Interactive Status Dropdown Pill
                          Row(
                            children: [
                              // Clock Icon + Formatted Time
                              const Icon(
                                Icons.access_time_rounded,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _formatStartDate(task.startDate),
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const Spacer(),

                              // Interactive Status Dropdown Pill
                              _buildInteractiveStatusDropdown(context),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(TaskPriority priority) {
    Color bg;
    Color textColor;

    switch (priority) {
      case TaskPriority.high:
        bg = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF8B1D2C);
        break;
      case TaskPriority.medium:
        bg = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
        break;
      case TaskPriority.low:
        bg = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF16A34A);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        priority.badgeLabel,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          fontFamily: AppTypography.fontFamily,
        ),
      ),
    );
  }

  Widget _buildInteractiveStatusDropdown(BuildContext context) {
    Color pillBg;
    Color pillColor;
    IconData statusIcon;

    switch (task.status) {
      case TaskStatus.inProgress:
        pillBg = const Color(0xFFFFEDD5);
        pillColor = const Color(0xFFEA580C);
        statusIcon = Icons.hourglass_bottom_rounded;
        break;
      case TaskStatus.completed:
        pillBg = const Color(0xFFDCFCE7);
        pillColor = const Color(0xFF16A34A);
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case TaskStatus.notStarted:
      case TaskStatus.all:
        pillBg = const Color(0xFFF1F5F9);
        pillColor = const Color(0xFF64748B);
        statusIcon = Icons.radio_button_unchecked_rounded;
        break;
    }

    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: AppColors.surface,
          elevation: 6,
        ),
      ),
      child: PopupMenuButton<TaskStatus>(
        onSelected: onStatusChanged,
        tooltip: 'تغيير حالة المهمة',
        offset: const Offset(0, 36),
        itemBuilder: (context) => [
          _buildMenuItem(
            TaskStatus.inProgress,
            'قيد التنفيذ',
            const Color(0xFFEA580C),
            Icons.hourglass_bottom_rounded,
          ),
          _buildMenuItem(
            TaskStatus.completed,
            'مكتملة',
            const Color(0xFF16A34A),
            Icons.check_circle_rounded,
          ),
          _buildMenuItem(
            TaskStatus.notStarted,
            'لم تبدأ',
            const Color(0xFF64748B),
            Icons.radio_button_unchecked_rounded,
          ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dropdown chevron icon
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: pillColor,
              ),
              const SizedBox(width: 4),

              // Status Icon
              Icon(statusIcon, size: 13, color: pillColor),
              const SizedBox(width: 5),

              // Status Text
              Text(
                task.status.arabicLabel,
                style: TextStyle(
                  color: pillColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  fontFamily: AppTypography.fontFamily,
                ),
              ),
              const SizedBox(width: 5),

              // // Status indicator dot
              // Container(
              //   width: 6,
              //   height: 6,
              //   decoration: BoxDecoration(
              //     color: pillColor,
              //     shape: BoxShape.circle,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<TaskStatus> _buildMenuItem(
    TaskStatus status,
    String label,
    Color color,
    IconData icon,
  ) {
    final isSelected = task.status == status;
    return PopupMenuItem<TaskStatus>(
      value: status,
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
          if (isSelected) Icon(Icons.check_rounded, color: color, size: 18),
        ],
      ),
    );
  }
}
