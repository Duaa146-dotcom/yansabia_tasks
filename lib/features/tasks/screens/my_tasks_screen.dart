import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../models/task_model.dart';
import '../models/task_status.dart';
import '../services/task_service.dart';
import '../widgets/weekly_calendar_card.dart';
import '../widgets/task_summary_card.dart';
import '../widgets/task_filter_chips.dart';
import '../widgets/task_card.dart';
import '../widgets/edit_task_bottom_sheet.dart';

/// My Tasks Screen matching Figma screenshot pixel-for-pixel in Arabic RTL
///
/// Features:
/// 1. Greeting header ("صباح الخير، م. أحمد الكعبي 👋" + "لديك 4 مهام مجدولة لهذا اليوم")
/// 2. Weekly calendar card ("الأسبوع الحالي" with 7 days and dark green active pill for today)
/// 3. Week-level filtering via previous/next week navigation buttons (`<` and `>`)
/// 4. Task completion summary card (dynamically computed for the selected week)
/// 5. Task filter chips (الكل, قيد التنفيذ, مكتملة, لم تبدأ) with dynamic week counts
/// 6. Task cards under "مهام الأسبوع" with right edge stripe, priority badge, and interactive status pill
/// 7. Footer banner ("«خير الناس أنفعهم للناس» - بوركت جهودك اليوم")
class MyTasksScreen extends StatefulWidget {
  /// Increment this counter from the parent to trigger a data reload.
  final int refreshTrigger;

  const MyTasksScreen({super.key, this.refreshTrigger = 0});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  final AuthService _authService = LaravelAuthService();
  final TaskService _taskService = LaravelTaskService();

  TaskStatus _selectedStatus = TaskStatus.all;
  int _weekOffset = 0; // 0 = Current week, -1 = Previous week, 1 = Next week

  List<TaskModel> _allUserTasks = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void didUpdateWidget(MyTasksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadTasks();
    }
  }

  UserModel? get currentUser => _authService.currentUser;

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final user = currentUser;
      final userId = user?.id;
      final tasks = await _taskService.getTasks(userId: userId);

      if (mounted) {
        setState(() {
          _allUserTasks = tasks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _updateTaskStatus(int taskId, TaskStatus newStatus) async {
    try {
      await _taskService.updateTaskStatus(taskId, newStatus);
      await _loadTasks();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'تم تحديث حالة المهمة إلى: ${newStatus.arabicLabel}',
                style: AppTypography.bodySmall.copyWith(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر تحديث حالة المهمة',
            style: AppTypography.bodySmall.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  /// Opens [EditTaskBottomSheet] for [task] and reloads the list on save/delete.
  Future<void> _openEditSheet(TaskModel task) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditTaskBottomSheet(task: task),
    );
    if (result == true && mounted) {
      await _loadTasks();
    }
  }

  DateTime _getSundayOfWeek(DateTime date) {
    // In Dart DateTime: Monday=1, ..., Saturday=6, Sunday=7
    final weekday = date.weekday;
    final daysToSubtract = weekday == 7 ? 0 : weekday;
    final sunday = date.subtract(Duration(days: daysToSubtract));
    return DateTime(sunday.year, sunday.month, sunday.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;
    final userName = user?.name ?? 'م. أحمد الكعبي';

    final now = DateTime.now();

    // 1. Calculate Active Week Boundaries (Sunday 00:00:00 to Saturday 23:59:59)
    final currentSunday = _getSundayOfWeek(now);
    final weekStart = currentSunday.add(Duration(days: _weekOffset * 7));
    final weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 6, 23, 59, 59, 999);

    // 2. Filter tasks belonging to the active week
    final weekTasks = _allUserTasks.where((t) {
      return !t.startDate.isBefore(weekStart) && !t.startDate.isAfter(weekEnd);
    }).toList();

    // 3. Dynamic Task Counts & Metrics for the active week
    final totalCount = weekTasks.length;
    final inProgressCount = weekTasks.where((t) => t.status == TaskStatus.inProgress).length;
    final completedCount = weekTasks.where((t) => t.status == TaskStatus.completed).length;
    final notStartedCount = weekTasks.where((t) => t.status == TaskStatus.notStarted).length;

    // Today's scheduled tasks count (across user's tasks)
    final todayTasksCount = _allUserTasks.where((t) => _isSameDay(t.startDate, now)).length;

    // Dynamic completion percentage for the active week
    final completionPercentage = totalCount > 0 ? ((completedCount / totalCount) * 100).round() : 0;

    // 4. Filter displayed tasks based on selected status filter
    List<TaskModel> displayedTasks = List.from(weekTasks);
    if (_selectedStatus != TaskStatus.all) {
      displayedTasks = displayedTasks.where((t) => t.status == _selectedStatus).toList();
    }

    return RefreshIndicator(
      onRefresh: _loadTasks,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Greeting Header
            Text(
              'صباح الخير، $userName 👋',
              style: AppTypography.headingLarge.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'لديك $todayTasksCount مهام مجدولة لهذا اليوم',
              style: AppTypography.bodySmall.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 16),

            // 2. Weekly Calendar Card (interactive week navigation, purely visual day items)
            WeeklyCalendarCard(
              weekOffset: _weekOffset,
              onWeekOffsetChanged: (newOffset) {
                setState(() {
                  _weekOffset = newOffset;
                });
              },
            ),

            const SizedBox(height: 16),

            // 3. Task Completion Summary Card (dynamically reflects selected week)
            TaskSummaryCard(
              totalCount: totalCount,
              completedCount: completedCount,
              inProgressCount: inProgressCount,
              notStartedCount: notStartedCount,
              completionPercentage: completionPercentage,
            ),

            const SizedBox(height: 16),

            // 4. Status Filter Chips (dynamically counts active week tasks)
            TaskFilterChips(
              selectedStatus: _selectedStatus,
              onStatusChanged: (status) {
                setState(() => _selectedStatus = status);
              },
              totalCount: totalCount,
              inProgressCount: inProgressCount,
              completedCount: completedCount,
              notStartedCount: notStartedCount,
            ),

            const SizedBox(height: 20),

            // 5. Section Title: "مهام الأسبوع"
            Text(
              'مهام الأسبوع',
              style: AppTypography.headingMedium.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            // 6. Task Cards List
            if (_isLoading) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ] else if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 36,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _loadTasks,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('إعادة المحاولة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (displayedTasks.isEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'لا توجد مهام مطابقة لهذا الأسبوع',
                      style: AppTypography.headingSmall.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'يمكنك تغيير حالة الفلتر أو التنقل بين الأسابيع لعرض المهام',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ] else ...[
              ...displayedTasks.map((task) {
                return TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => _openEditSheet(task),
                  onStatusChanged: (newStatus) {
                    _updateTaskStatus(task.id, newStatus);
                  },
                );
              }),
            ],

            const SizedBox(height: 16),

            // 7. Footer Banner: «خير الناس أنفعهم للناس» - بوركت جهودك اليوم
            _buildFooterBanner(),

            const SizedBox(height: 90), // Bottom padding to comfortably clear the floating BottomNavBar
          ],
        ),
      ),
    );
  }

  Widget _buildFooterBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCFCE7), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '«خير الناس أنفعهم للناس» - بوركت جهودك اليوم',
              style: AppTypography.bodySmall.copyWith(
                color: const Color(0xFF166534),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
