import '../../tasks/models/task_model.dart';
import '../../tasks/models/task_status.dart';
import 'report_filter.dart';

/// Aggregated Task Report Summary Model
///
/// Computed dynamically from a list of [TaskModel] filtered by `user_id` and `start_date`,
/// not a separate database table.
class TaskReportSummary {
  final ReportFilter filter;
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int notStartedTasks;
  final double completionRate; // 0.0 - 100.0 %
  final List<TaskModel> tasks;
  final DateTime generatedAt;

  const TaskReportSummary({
    required this.filter,
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.notStartedTasks,
    required this.completionRate,
    required this.tasks,
    required this.generatedAt,
  });

  factory TaskReportSummary.fromTasks({
    required ReportFilter filter,
    required List<TaskModel> taskList,
  }) {
    final total = taskList.length;
    final completed = taskList.where((t) => t.status == TaskStatus.completed).length;
    final inProgress = taskList.where((t) => t.status == TaskStatus.inProgress).length;
    final notStarted = taskList.where((t) => t.status == TaskStatus.notStarted).length;

    final rate = total > 0 ? ((completed / total) * 100) : 0.0;

    return TaskReportSummary(
      filter: filter,
      totalTasks: total,
      completedTasks: completed,
      inProgressTasks: inProgress,
      notStartedTasks: notStarted,
      completionRate: rate,
      tasks: taskList,
      generatedAt: DateTime.now(),
    );
  }
}
