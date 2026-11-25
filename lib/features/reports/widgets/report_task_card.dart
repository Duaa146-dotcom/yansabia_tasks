import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/models/task_priority.dart';
import '../../tasks/models/task_status.dart';
import '../utils/report_date_utils.dart';

/// Report Task Card matching Figma screenshot pixel-for-pixel in Arabic RTL
///
/// Features:
/// - Right-edge colored vertical accent stripe (Burgundy for High, Green for Medium, Slate for Low)
///   drawn with Positioned in a Stack to eliminate any vertical IntrinsicHeight overflow.
/// - Bold task title & 2-line clean description
/// - Bottom Row: Status pill and Date Only (No clock/hours time)
class ReportTaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;

  const ReportTaskCard({super.key, required this.task, this.onTap});

  Color _getRightEdgeAccent() {
    switch (task.priority) {
      case TaskPriority.high:
        return const Color(0xFF8B1D2C); // Burgundy accent
      case TaskPriority.medium:
        return const Color(0xFF0F6848); // Signature dark green
      case TaskPriority.low:
        return const Color(0xFF64748B); // Slate
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Right-edge colored vertical stripe pinned to the exact full height
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: 5,
              child: Container(color: _getRightEdgeAccent()),
            ),

            // Card Body (with right padding clearing the stripe)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: 18,
                    left: 14,
                    top: 12,
                    bottom: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Title
                      Text(
                        task.title,
                        style: AppTypography.headingSmall.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      if (task.description != null &&
                          task.description!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        // Description
                        Text(
                          task.description!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      const SizedBox(height: 10),

                      // Bottom Row: Status pill & Date Only (No clock times)
                      Row(
                        children: [
                          // Status Badge Pill

                          // Date Only with Calendar Icon (strictly Gregorian, no clock time)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ReportDateUtils.formatTaskDateOnly(
                                  task.startDate,
                                ),
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),
                          _buildStatusBadge(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color bg;
    Color textColor;
    Widget icon;
    String label;

    switch (task.status) {
      case TaskStatus.inProgress:
        bg = const Color(0xFFFFEDD5);
        textColor = const Color(0xFFB45309);
        label = 'قيد التنفيذ';
        icon = Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(left: 5),
          decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
        );
        break;
      case TaskStatus.completed:
        bg = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF16A34A);
        label = 'مكتملة';
        icon = Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Icon(Icons.check_rounded, color: textColor, size: 14),
        );
        break;
      case TaskStatus.notStarted:
      case TaskStatus.all:
        bg = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
        label = 'لم تبدأ';
        icon = Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(left: 5),
          decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
