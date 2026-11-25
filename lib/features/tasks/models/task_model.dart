import 'task_status.dart';
import 'task_priority.dart';

/// Task Model matching MySQL `tasks` table schema
class TaskModel {
  final int id;
  final int userId;
  final String title;
  final String? description;
  final DateTime startDate;
  final TaskStatus status;
  final TaskPriority priority;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.startDate,
    required this.status,
    required this.priority,
  });

  bool get isCompleted => status == TaskStatus.completed;
  bool get isInProgress => status == TaskStatus.inProgress;
  bool get isNotStarted => status == TaskStatus.notStarted;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      startDate: DateTime.parse(json['start_date'] as String),
      status: TaskStatus.fromString(json['status'] as String?),
      priority: TaskPriority.fromString(json['priority'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'start_date': startDate.toIso8601String(),
      'status': status.value,
      'priority': priority.value,
    };
  }

  TaskModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    DateTime? startDate,
    TaskStatus? status,
    TaskPriority? priority,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => title;
}
