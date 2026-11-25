import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/models/task_status.dart';
import '../../tasks/services/task_service.dart';
import '../models/report_filter.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';
import '../utils/report_date_utils.dart';
import '../widgets/completion_summary_card.dart';
import '../widgets/manager_employee_selector.dart';
import '../widgets/period_filter_selector.dart';
import '../widgets/report_footer_card.dart';
import '../widgets/report_task_card.dart';

/// Reports Screen matching Figma screenshots pixel-for-pixel in Arabic RTL
///
/// Features:
/// 1. Manager Department-Employee Selector bar (displayed only when user is manager)
/// 2. Completion Summary Card (dynamically computed for the selected target user)
/// 3. 4-State Period Filter (أسبوعي, شهري, سنوي, مخصص) with interactive navigation
/// 4. Dynamic Task Log ("سجل المهام" + "مُحدث آلياً") displaying filtered tasks for selected employee
/// 5. Footer card with one-tap official PDF generation
/// 6. Direct PDF export using selected target employee's name in filename and header
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => ReportsScreenState();
}

class ReportsScreenState extends State<ReportsScreen> {
  final AuthService _authService = MockAuthService();
  final TaskService _taskService = MockTaskService();
  final ReportService _reportService = MockReportService();

  DateFilterType _filterType = DateFilterType.weekly;

  // Navigation Offsets
  int _weekOffset = 0;
  int _monthOffset = 0;
  int _yearOffset = 0;

  // Custom Range Dates: Default to 1st of current month until today
  late DateTime _customStartDate;
  late DateTime _customEndDate;

  // Active target user state for manager switching
  UserModel? _currentUser;
  UserModel? _selectedTargetUser;
  List<UserModel> _departmentEmployees = [];
  String _departmentName = 'قسم تقنية المعلومات';

  List<TaskModel> _allUserTasks = [];
  bool _isLoading = true;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // Default custom range: 1st of current month to today
    _customStartDate = DateTime(now.year, now.month, 1);
    _customEndDate = DateTime(now.year, now.month, now.day);

    _currentUser = _authService.currentUser;
    _selectedTargetUser = _currentUser;

    if (_currentUser?.isManager == true) {
      _loadManagerDepartmentData();
    }

    _loadUserTasks();
  }

  UserModel? get currentUser => _authService.currentUser;

  Future<void> _loadManagerDepartmentData() async {
    final user = _currentUser;
    if (user != null) {
      try {
        final employees =
            await _authService.getDepartmentEmployees(user.departmentId);
        final departments = await _authService.getDepartments();
        final match = departments.firstWhere(
          (d) => d.id == user.departmentId,
          orElse: () => departments.first,
        );
        if (mounted) {
          setState(() {
            _departmentEmployees = employees;
            _departmentName = match.name;
          });
        }
      } catch (_) {}
    }
  }

  Future<void> _loadUserTasks() async {
    setState(() => _isLoading = true);
    try {
      final targetUserId =
          _selectedTargetUser?.id ?? _currentUser?.id ?? 2;
      final tasks = await _taskService.getTasks(userId: targetUserId);

      if (mounted) {
        setState(() {
          _allUserTasks = tasks;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Calculates the active filter range (start and end) based on selected period
  ({DateTime start, DateTime end}) _getActivePeriodRange() {
    final now = DateTime.now();
    switch (_filterType) {
      case DateFilterType.weekly:
        return ReportDateUtils.getWeekBoundaries(now, _weekOffset);
      case DateFilterType.monthly:
        return ReportDateUtils.getMonthBoundaries(now, _monthOffset);
      case DateFilterType.yearly:
        return ReportDateUtils.getYearBoundaries(now, _yearOffset);
      case DateFilterType.custom:
        final start = DateTime(
            _customStartDate.year, _customStartDate.month, _customStartDate.day);
        final end = DateTime(_customEndDate.year, _customEndDate.month,
            _customEndDate.day, 23, 59, 59);
        return (start: start, end: end);
    }
  }

  /// Public method called by MainShellScreen's center download action or footer card
  Future<void> exportPdf() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);

    // 1. Show clean lightweight Arabic loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(width: 18),
                Flexible(
                  child: Text(
                    'جاري تجهيز وتنزيل التقرير...',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final range = _getActivePeriodRange();
      final targetUser = _selectedTargetUser ?? _currentUser;

      final filter = ReportFilter(
        dateFilterType: _filterType,
        startDate: range.start,
        endDate: range.end,
        userId: targetUser?.id ?? 2,
        userName: targetUser?.name ?? 'م. أحمد الكعبي',
      );

      final summary = await _reportService.generateReport(filter);

      // 2. Dismiss loading dialog right before presenting the result dialog
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;
      await _reportService.exportAndDownloadReport(summary, context);
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'حدث خطأ أثناء تصدير التقرير: $e',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final range = _getActivePeriodRange();

    // 1. Dynamically filter tasks for the selected target user falling inside the active period
    final filteredTasks = _allUserTasks.where((task) {
      final taskDate =
          DateTime(task.startDate.year, task.startDate.month, task.startDate.day);
      final periodStart =
          DateTime(range.start.year, range.start.month, range.start.day);
      final periodEnd = DateTime(
          range.end.year, range.end.month, range.end.day, 23, 59, 59);

      return (taskDate.isAfter(periodStart) ||
              taskDate.isAtSameMomentAs(periodStart)) &&
          (taskDate.isBefore(periodEnd) ||
              taskDate.isAtSameMomentAs(periodEnd));
    }).toList();

    // 2. Dynamically compute summary counters & metrics
    final totalCount = filteredTasks.length;
    final completedCount =
        filteredTasks.where((t) => t.status == TaskStatus.completed).length;
    final inProgressCount =
        filteredTasks.where((t) => t.status == TaskStatus.inProgress).length;
    final notStartedCount =
        filteredTasks.where((t) => t.status == TaskStatus.notStarted).length;

    final completionPercentage =
        totalCount > 0 ? ((completedCount / totalCount) * 100).round() : 0;

    final isManager = _currentUser?.isManager == true;

    return RefreshIndicator(
      onRefresh: _loadUserTasks,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Manager Employee Selector Bar (Displayed only for Managers)
            if (isManager && _currentUser != null && _selectedTargetUser != null)
              ManagerEmployeeSelector(
                manager: _currentUser!,
                departmentEmployees: _departmentEmployees,
                selectedTargetUser: _selectedTargetUser!,
                departmentName: _departmentName,
                onTargetUserChanged: (user) {
                  setState(() {
                    _selectedTargetUser = user;
                  });
                  _loadUserTasks();
                },
              ),

            // 2. Completion Summary Card ("ملخص الإنجاز")
            CompletionSummaryCard(
              totalCount: totalCount,
              completedCount: completedCount,
              inProgressCount: inProgressCount,
              notStartedCount: notStartedCount,
              completionPercentage: completionPercentage,
            ),

            const SizedBox(height: 16),

            // 3. Period Filter & Date Range Selector (4 states)
            PeriodFilterSelector(
              selectedType: _filterType,
              onTypeChanged: (type) {
                setState(() {
                  _filterType = type;
                  // When selecting Custom, initialize to first of current month and today
                  if (type == DateFilterType.custom) {
                    final now = DateTime.now();
                    _customStartDate = DateTime(now.year, now.month, 1);
                    _customEndDate = DateTime(now.year, now.month, now.day);
                  }
                });
              },
              weekOffset: _weekOffset,
              monthOffset: _monthOffset,
              yearOffset: _yearOffset,
              onPrevious: () {
                setState(() {
                  if (_filterType == DateFilterType.weekly) _weekOffset--;
                  if (_filterType == DateFilterType.monthly) _monthOffset--;
                  if (_filterType == DateFilterType.yearly) _yearOffset--;
                });
              },
              onNext: () {
                setState(() {
                  if (_filterType == DateFilterType.weekly) _weekOffset++;
                  if (_filterType == DateFilterType.monthly) _monthOffset++;
                  if (_filterType == DateFilterType.yearly) _yearOffset++;
                });
              },
              startDate: range.start,
              endDate: range.end,
              customStartDate: _customStartDate,
              customEndDate: _customEndDate,
              onCustomStartDateChanged: (date) {
                setState(() => _customStartDate = date);
              },
              onCustomEndDateChanged: (date) {
                setState(() => _customEndDate = date);
              },
            ),

            const SizedBox(height: 20),

            // 4. Dynamic Task Log Section Header ("سجل المهام" + "مُحدث آلياً")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Right in RTL: Icon + "سجل المهام"
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.feed_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'سجل المهام',
                      style: AppTypography.headingMedium.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),

                // Left in RTL: "مُحدث آلياً"
                Text(
                  'مُحدث آلياً',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 5. Task Cards List
            if (_isLoading) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ] else if (filteredTasks.isEmpty) ...[
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'لا توجد مهام مسجلة ضمن هذه الفترة',
                      style: AppTypography.headingSmall.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'يمكنك تغيير الفترة أو التنقل بين التواريخ لعرض مهام الفترات الأخرى',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              ...filteredTasks.map((task) {
                return ReportTaskCard(
                  key: ValueKey(task.id),
                  task: task,
                );
              }),
            ],

            const SizedBox(height: 14),

            // 6. Footer Card: "نهاية المهام المسجلة للفترة" + PDF generator action
            ReportFooterCard(
              onGeneratePdf: _isExportingPdf ? null : exportPdf,
            ),

            const SizedBox(height: 90), // Bottom padding to clear floating nav bar
          ],
        ),
      ),
    );
  }
}
