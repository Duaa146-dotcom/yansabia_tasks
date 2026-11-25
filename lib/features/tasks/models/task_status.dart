import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Task Status Enum matching MySQL `tasks.status` column
enum TaskStatus {
  all('all', 'الكل'),
  inProgress('in_progress', 'قيد التنفيذ'),
  completed('completed', 'مكتملة'),
  notStarted('not_started', 'لم تبدأ');

  final String value;
  final String arabicLabel;

  const TaskStatus(this.value, this.arabicLabel);

  static TaskStatus fromString(String? value) {
    switch (value) {
      case 'in_progress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'not_started':
        return TaskStatus.notStarted;
      default:
        return TaskStatus.notStarted;
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.completed:
        return AppColors.statusCompleted;
      case TaskStatus.inProgress:
        return AppColors.statusInProgress;
      case TaskStatus.notStarted:
        return AppColors.statusNotStarted;
      case TaskStatus.all:
        return AppColors.primary;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case TaskStatus.completed:
        return AppColors.statusCompletedBg;
      case TaskStatus.inProgress:
        return AppColors.statusInProgressBg;
      case TaskStatus.notStarted:
        return AppColors.statusNotStartedBg;
      case TaskStatus.all:
        return AppColors.primarySurface;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskStatus.completed:
        return Icons.check_circle_rounded;
      case TaskStatus.inProgress:
        return Icons.timelapse_rounded;
      case TaskStatus.notStarted:
        return Icons.radio_button_unchecked_rounded;
      case TaskStatus.all:
        return Icons.filter_list_rounded;
    }
  }
}
