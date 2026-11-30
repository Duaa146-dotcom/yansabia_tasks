import 'dart:async';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/task_model.dart';
import '../models/task_status.dart';

/// Task Service Interface
abstract class TaskService {
  Future<List<TaskModel>> getTasks({
    int? userId,
    DateTime? startDate,
    TaskStatus? status,
  });

  Future<TaskModel> getTaskById(int taskId);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<TaskModel> updateTaskStatus(int taskId, TaskStatus status);
  Future<bool> deleteTask(int taskId);
}

/// Real Laravel Sanctum REST API Task Service Implementation
class LaravelTaskService implements TaskService {
  static final LaravelTaskService _instance = LaravelTaskService._internal();
  factory LaravelTaskService() => _instance;
  LaravelTaskService._internal();

  final ApiClient _apiClient = ApiClient();

  @override
  Future<List<TaskModel>> getTasks({
    int? userId,
    DateTime? startDate,
    TaskStatus? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (userId != null && userId > 0) {
        queryParams['user_id'] = userId;
      }
      if (startDate != null) {
        queryParams['start_date'] =
            '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
      }
      if (status != null && status != TaskStatus.all) {
        queryParams['status'] = status.value;
      }

      final response = await _apiClient.get(
        ApiEndpoints.tasks,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is Map && response['data'] is List) {
        final list = response['data'] as List;
        final tasks = list.map((e) => TaskModel.fromJson(e as Map<String, dynamic>)).toList();
        // Sort: newest start date first
        tasks.sort((a, b) {
          final dateComp = b.startDate.compareTo(a.startDate);
          if (dateComp != 0) return dateComp;
          return a.priority.index.compareTo(b.priority.index);
        });
        return tasks;
      }
      return [];
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر تحميل المهام: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> getTaskById(int taskId) async {
    try {
      final response = await _apiClient.get(ApiEndpoints.taskDetails(taskId));
      if (response is Map && response['data'] is Map) {
        return TaskModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw ApiException(message: 'المهمة غير موجودة');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر تحميل تفاصيل المهمة: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      // NOTE: user_id is explicitly NOT sent in the request body because
      // the Laravel backend resolves task ownership from the Sanctum token via Auth::id().
      final body = task.toJson(includeUserId: false);

      final response = await _apiClient.post(
        ApiEndpoints.tasks,
        body: body,
      );

      if (response is Map && response['data'] is Map) {
        return TaskModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw ApiException(message: response is Map && response['message'] != null
          ? response['message'].toString()
          : 'تعذر إنشاء المهمة');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر إنشاء المهمة: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      final body = task.toJson(includeUserId: false);
      final response = await _apiClient.put(
        ApiEndpoints.taskDetails(task.id),
        body: body,
      );

      if (response is Map && response['data'] is Map) {
        return TaskModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw ApiException(message: 'تعذر تحديث المهمة');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر تحديث المهمة: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> updateTaskStatus(int taskId, TaskStatus status) async {
    try {
      final response = await _apiClient.patch(
        ApiEndpoints.updateTaskStatus(taskId),
        body: {
          'status': status.value,
        },
      );

      if (response is Map && response['data'] is Map) {
        return TaskModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw ApiException(message: 'تعذر تحديث حالة المهمة');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر تحديث حالة المهمة: ${e.toString()}');
    }
  }

  @override
  Future<bool> deleteTask(int taskId) async {
    try {
      await _apiClient.delete(ApiEndpoints.taskDetails(taskId));
      return true;
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر حذف المهمة: ${e.toString()}');
    }
  }
}
