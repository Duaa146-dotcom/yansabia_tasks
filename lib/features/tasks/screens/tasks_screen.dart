import 'package:flutter/material.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/summary_stat_card.dart';
import '../../auth/models/user_model.dart';
import '../../auth/models/user_role.dart';
import '../../auth/services/auth_service.dart';
import '../models/task_model.dart';
import '../models/task_status.dart';
import '../services/task_service.dart';
import '../widgets/status_filter_bar.dart';
import '../widgets/task_card.dart';

/// Main Home / Tasks Shell Screen for "ينابيع الخير"
///
/// Adapts dynamically based on the logged-in user role:
/// - Employee: sees their assigned daily and weekly tasks
/// - Manager: sees department tasks, team summary metrics, and status controls
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final AuthService _authService = LaravelAuthService();
  final TaskService _taskService = LaravelTaskService();

  TaskStatus _selectedStatus = TaskStatus.all;
  List<TaskModel> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  UserModel? get currentUser => _authService.currentUser;

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final user = currentUser;
      // If manager, view all department tasks; if employee, view their tasks
      final userId = user?.role == UserRole.manager ? null : user?.id;
      final tasks = await _taskService.getTasks(
        userId: userId,
        status: _selectedStatus == TaskStatus.all ? null : _selectedStatus,
      );
      if (mounted) {
        setState(() {
          _tasks = tasks;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateTaskStatus(int taskId, TaskStatus status) async {
    try {
      await _taskService.updateTaskStatus(taskId, status);
      await _loadTasks();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحديث حالة المهمة إلى: ${status.arabicLabel}'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحديث حالة المهمة'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;
    final totalCount = _tasks.length;
    final inProgressCount = _tasks
        .where((t) => t.status == TaskStatus.inProgress)
        .length;
    final completedCount = _tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          user?.role == UserRole.manager ? 'إدارة مهام القسم' : 'مهامي اليومية',
          style: AppTypography.headingMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.textSecondary,
            ),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTasks,
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // User Profile Banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.primarySurface,
                          child: Icon(
                            user?.role == UserRole.manager
                                ? Icons.admin_panel_settings_rounded
                                : Icons.person_rounded,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'منسوب المؤسسة',
                                style: AppTypography.headingSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.jobTitle ?? 'ينابيع الخير',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: user?.role == UserRole.manager
                                ? AppColors.roleManagerBg
                                : AppColors.roleEmployeeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            user?.role.arabicLabel ?? '',
                            style: AppTypography.labelSmall.copyWith(
                              color: user?.role == UserRole.manager
                                  ? AppColors.roleManager
                                  : AppColors.roleEmployee,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Summary Stat Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SummaryStatCard(
                          title: 'إجمالي المهام',
                          value: '$totalCount',
                          icon: Icons.assignment_outlined,
                          color: AppColors.primary,
                          backgroundColor: AppColors.primarySurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SummaryStatCard(
                          title: 'قيد التنفيذ',
                          value: '$inProgressCount',
                          icon: Icons.pending_actions_rounded,
                          color: AppColors.statusInProgress,
                          backgroundColor: AppColors.statusInProgressBg,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SummaryStatCard(
                          title: 'مكتملة',
                          value: '$completedCount',
                          icon: Icons.task_alt_rounded,
                          color: AppColors.statusCompleted,
                          backgroundColor: AppColors.statusCompletedBg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 18)),

              // Status Filter Bar
              SliverToBoxAdapter(
                child: StatusFilterBar(
                  selectedStatus: _selectedStatus,
                  onStatusChanged: (status) {
                    setState(() => _selectedStatus = status);
                    _loadTasks();
                  },
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // Tasks List or Empty State
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (_tasks.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 56,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد مهام مطابقة حالياً',
                          style: AppTypography.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final task = _tasks[index];
                      return TaskCard(
                        task: task,
                        onStatusChanged: (newStatus) {
                          _updateTaskStatus(task.id, newStatus);
                        },
                      );
                    }, childCount: _tasks.length),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }
}
