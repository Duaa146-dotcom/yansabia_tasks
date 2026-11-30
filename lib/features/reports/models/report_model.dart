import '../../tasks/models/task_model.dart';
import '../../tasks/models/task_status.dart';
import 'report_filter.dart';

/// Aggregated Task Report Summary Model matching Laravel API Contract `/reports/summary`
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

  /// Factory helper when calculating locally from task list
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

  /// Factory constructor to parse Laravel REST API `/reports/summary` response
  factory TaskReportSummary.fromJson(Map<String, dynamic> json, ReportFilter currentFilter) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final taskListJson = json['tasks'] as List? ?? [];

    final total = summary['total_tasks'] is int
        ? summary['total_tasks'] as int
        : (summary['total_tasks'] != null
            ? int.tryParse(summary['total_tasks'].toString()) ?? 0
            : 0);

    final completed = summary['completed_tasks'] is int
        ? summary['completed_tasks'] as int
        : (summary['completed_tasks'] != null
            ? int.tryParse(summary['completed_tasks'].toString()) ?? 0
            : 0);

    final inProgress = summary['in_progress_tasks'] is int
        ? summary['in_progress_tasks'] as int
        : (summary['in_progress_tasks'] != null
            ? int.tryParse(summary['in_progress_tasks'].toString()) ?? 0
            : 0);

    final notStarted = summary['not_started_tasks'] is int
        ? summary['not_started_tasks'] as int
        : (summary['not_started_tasks'] != null
            ? int.tryParse(summary['not_started_tasks'].toString()) ?? 0
            : 0);

    final rate = summary['completion_rate'] is num
        ? (summary['completion_rate'] as num).toDouble()
        : (summary['completion_rate'] != null
            ? double.tryParse(summary['completion_rate'].toString()) ?? 0.0
            : (total > 0 ? (completed / total) * 100 : 0.0));

    final parsedTasks = taskListJson
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();

    DateTime genAt = DateTime.now();
    if (json['generated_at'] != null) {
      try {
        genAt = DateTime.parse(json['generated_at'].toString());
      } catch (_) {}
    }

    return TaskReportSummary(
      filter: currentFilter,
      totalTasks: total,
      completedTasks: completed,
      inProgressTasks: inProgress,
      notStartedTasks: notStarted,
      completionRate: rate,
      tasks: parsedTasks,
      generatedAt: genAt,
    );
  }
}
