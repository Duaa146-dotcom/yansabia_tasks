import 'package:flutter/material.dart';
import '../../features/tasks/models/task_status.dart';
import '../theme/app_typography.dart';

/// Reusable Badge for Task Status (Zero Duplication)
class StatusBadge extends StatelessWidget {
  final TaskStatus status;
  final bool showIcon;
  final EdgeInsetsGeometry padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              status.icon,
              size: 13,
              color: status.color,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            status.arabicLabel,
            style: AppTypography.badgeText.copyWith(
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
