import 'package:flutter/material.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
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
/// Data flow (live API):
///   1. On load / on employee switch / on period change → calls
///      `ReportService.generateReport(filter)` which hits
///      `GET /api/v1/reports/summary?user_id=&filter_type=&start_date=&end_date=`
///   2. The returned [TaskReportSummary] drives summary cards, completion %, and task list.
///   3. PDF export re-uses the same most-recent [TaskReportSummary] (or re-fetches if null).
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => ReportsScreenState();
}

class ReportsScreenState extends State<ReportsScreen> {
  final AuthService _authService = LaravelAuthService();
  final ReportService _reportService = LaravelReportService();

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
  String _departmentName = '';

  // Report state driven by API response
  TaskReportSummary? _currentReport;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _customStartDate = DateTime(now.year, now.month, 1);
    _customEndDate = DateTime(now.year, now.month, now.day);

    _currentUser = _authService.currentUser;
    _selectedTargetUser = _currentUser;

    if (_currentUser?.isManager == true) {
      _loadManagerDepartmentData();
    }

    _loadReport();
  }

  UserModel? get currentUser => _authService.currentUser;

  // ─── Helpers ────────────────────────────────────────────────────────────────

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
        return (
          start: DateTime(
              _customStartDate.year, _customStartDate.month, _customStartDate.day),
          end: DateTime(
              _customEndDate.year, _customEndDate.month, _customEndDate.day, 23, 59, 59),
        );
    }
  }

  /// Builds a [ReportFilter] for the currently selected user and period.
  ReportFilter _buildCurrentFilter() {
    final range = _getActivePeriodRange();
    final targetUser = _selectedTargetUser ?? _currentUser;
    return ReportFilter(
      dateFilterType: _filterType,
      startDate: range.start,
      endDate: range.end,
      userId: targetUser?.id,
      userName: targetUser?.name,
    );
  }

  // ─── Data Loading ────────────────────────────────────────────────────────────

  /// Loads department employees list for the manager's selector bar.
  Future<void> _loadManagerDepartmentData() async {
    final user = _currentUser;
    if (user == null) return;
    try {
      final employees = await _authService.getDepartmentEmployees(user.departmentId);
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

  /// Core report loader: calls `GET /api/v1/reports/summary` with the full filter
  /// including the explicitly selected `user_id`, `filter_type`, `start_date`, and `end_date`.
  Future<void> _loadReport() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final filter = _buildCurrentFilter();
      final report = await _reportService.generateReport(filter);
      if (mounted) {
        setState(() {
          _currentReport = report;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      String msg = 'تعذر تحميل التقرير';
      if (e is ApiException) {
        msg = e.message;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = msg;
      });
    }
  }

  /// Called when manager selects a different target employee (or switches back to themselves).
  void _onTargetUserChanged(UserModel user) {
    setState(() {
      _selectedTargetUser = user;
      // Clear stale report immediately so loading indicator shows
      _currentReport = null;
    });
    _loadReport();
  }

  /// Called when the period type changes (weekly / monthly / yearly / custom).
  void _onFilterTypeChanged(DateFilterType type) {
    setState(() {
      _filterType = type;
      if (type == DateFilterType.custom) {
        final now = DateTime.now();
        _customStartDate = DateTime(now.year, now.month, 1);
        _customEndDate = DateTime(now.year, now.month, now.day);
      }
      _currentReport = null;
    });
    _loadReport();
  }

  /// Called when navigating backward in the period (previous week / month / year).
  void _onPrevious() {
    setState(() {
      if (_filterType == DateFilterType.weekly) _weekOffset--;
      if (_filterType == DateFilterType.monthly) _monthOffset--;
      if (_filterType == DateFilterType.yearly) _yearOffset--;
      _currentReport = null;
    });
    _loadReport();
  }

  /// Called when navigating forward in the period (next week / month / year).
  void _onNext() {
    setState(() {
      if (_filterType == DateFilterType.weekly) _weekOffset++;
      if (_filterType == DateFilterType.monthly) _monthOffset++;
      if (_filterType == DateFilterType.yearly) _yearOffset++;
      _currentReport = null;
    });
    _loadReport();
  }

  // ─── PDF Export ───────────────────────────────────────────────────────────────

  /// Public method called by MainShellScreen's center download action or footer card.
  Future<void> exportPdf() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      // Re-use the already-fetched report if available, otherwise fetch fresh
      TaskReportSummary summary;
      if (_currentReport != null) {
        summary = _currentReport!;
      } else {
        final filter = _buildCurrentFilter();
        summary = await _reportService.generateReport(filter);
      }

      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      if (!mounted) return;
      await _reportService.exportAndDownloadReport(summary, context);
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'حدث خطأ أثناء تصدير التقرير: ${e is ApiException ? e.message : e.toString()}',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final range = _getActivePeriodRange();
    final isManager = _currentUser?.isManager == true;

    // Extract metrics from API response (or zeros while loading)
    final report = _currentReport;
    final totalCount = report?.totalTasks ?? 0;
    final completedCount = report?.completedTasks ?? 0;
    final inProgressCount = report?.inProgressTasks ?? 0;
    final notStartedCount = report?.notStartedTasks ?? 0;
    final completionPercentage = totalCount > 0
        ? ((completedCount / totalCount) * 100).round()
        : 0;
    final filteredTasks = report?.tasks ?? [];

    return RefreshIndicator(
      onRefresh: _loadReport,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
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
                onTargetUserChanged: _onTargetUserChanged,
              ),

            // 2. Completion Summary Card (\"ملخص الإنجاز\")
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
              onTypeChanged: _onFilterTypeChanged,
              weekOffset: _weekOffset,
              monthOffset: _monthOffset,
              yearOffset: _yearOffset,
              onPrevious: _onPrevious,
              onNext: _onNext,
              startDate: range.start,
              endDate: range.end,
              customStartDate: _customStartDate,
              customEndDate: _customEndDate,
              onCustomStartDateChanged: (date) {
                setState(() {
                  _customStartDate = date;
                  _currentReport = null;
                });
                _loadReport();
              },
              onCustomEndDateChanged: (date) {
                setState(() {
                  _customEndDate = date;
                  _currentReport = null;
                });
                _loadReport();
              },
            ),

            const SizedBox(height: 20),

            // 4. Dynamic Task Log Section Header (\"سجل المهام\" + \"مُحدث آلياً\")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.feed_outlined, color: AppColors.primary, size: 20),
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
            ] else if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 36, color: AppColors.error),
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
                      onPressed: _loadReport,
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
            ] else if (filteredTasks.isEmpty) ...[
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
                    const Icon(Icons.assignment_outlined,
                        size: 40, color: AppColors.primary),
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
                return ReportTaskCard(key: ValueKey(task.id), task: task);
              }),
            ],

            const SizedBox(height: 14),

            // 6. Footer Card: PDF generator action
            ReportFooterCard(onGeneratePdf: _isExportingPdf ? null : exportPdf),

            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}
