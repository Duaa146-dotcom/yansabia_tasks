import 'task_status.dart';
import 'task_priority.dart';

/// Task Model matching MySQL `tasks` table schema & Laravel REST API Contract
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

  static DateTime _parseDate(dynamic dateVal) {
    if (dateVal == null) return DateTime.now();
    if (dateVal is DateTime) return dateVal;
    final dateStr = dateVal.toString();
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      // If date is like '2026-01-20' or has custom format
      try {
        final parts = dateStr.split('-');
        if (parts.length == 3) {
          return DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2].substring(0, 2)),
          );
        }
      } catch (_) {}
      return DateTime.now();
    }
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : (json['user_id'] != null ? int.parse(json['user_id'].toString()) : 0),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      startDate: _parseDate(json['start_date']),
      status: TaskStatus.fromString(json['status']?.toString()),
      priority: TaskPriority.fromString(json['priority']?.toString()),
    );
  }

  /// Converts to JSON for API requests
  /// Note: user_id is excluded when creating a task if user_id is 0 or backend resolves it from auth
  Map<String, dynamic> toJson({bool includeUserId = true}) {
    final map = <String, dynamic>{
      'title': title,
      if (description != null) 'description': description,
      'start_date':
          '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
      'status': status.value,
      'priority': priority.value,
    };
    if (id > 0) {
      map['id'] = id;
    }
    if (includeUserId && userId > 0) {
      map['user_id'] = userId;
    }
    return map;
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
