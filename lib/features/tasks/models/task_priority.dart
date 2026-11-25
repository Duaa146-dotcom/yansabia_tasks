import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Task Priority Enum matching MySQL `tasks.priority` column
enum TaskPriority {
  high('high', 'عالية'),
  medium('medium', 'متوسطة'),
  low('low', 'منخفضة');

  final String value;
  final String arabicLabel;

  const TaskPriority(this.value, this.arabicLabel);

  /// Label matching Figma priority pill badge ("أولوية قصوى", "أولوية متوسطة", "أولوية منخفضة")
  String get badgeLabel {
    switch (this) {
      case TaskPriority.high:
        return 'أولوية قصوى';
      case TaskPriority.medium:
        return 'أولوية متوسطة';
      case TaskPriority.low:
        return 'أولوية منخفضة';
    }
  }

  static TaskPriority fromString(String? value) {
    switch (value) {
      case 'high':
        return TaskPriority.high;
      case 'medium':
        return TaskPriority.medium;
      case 'low':
        return TaskPriority.low;
      default:
        return TaskPriority.medium;
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case TaskPriority.high:
        return AppColors.priorityHighBg;
      case TaskPriority.medium:
        return AppColors.priorityMediumBg;
      case TaskPriority.low:
        return AppColors.priorityLowBg;
    }
  }
}
