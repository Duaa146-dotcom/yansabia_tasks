import 'package:flutter/material.dart';
import '../../features/tasks/models/task_priority.dart';
import '../theme/app_typography.dart';

/// Reusable Badge for Task Priority (Zero Duplication)
class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final EdgeInsetsGeometry padding;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: priority.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: priority.color,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            priority.arabicLabel,
            style: AppTypography.badgeText.copyWith(
              color: priority.color,
            ),
          ),
        ],
      ),
    );
  }
}
