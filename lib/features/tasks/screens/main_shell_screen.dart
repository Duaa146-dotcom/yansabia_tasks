import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';
import '../../reports/screens/reports_screen.dart';
import '../widgets/add_task_bottom_sheet.dart';
import 'my_tasks_screen.dart';

/// Main Shell Screen providing the persistent Top AppBar and Bottom Navigation Bar
/// matching the Figma screenshots pixel-for-pixel in Arabic RTL
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  int _myTasksRefreshTrigger = 0;
  final AuthService _authService = LaravelAuthService();
  String _departmentName = 'قسم تقنية المعلومات';
  bool _isDownloadingPdf = false;

  // GlobalKey to trigger exportPdf on the active ReportsScreen
  final GlobalKey<ReportsScreenState> _reportsKey =
      GlobalKey<ReportsScreenState>();

  @override
  void initState() {
    super.initState();
    _loadDepartment();
  }

  UserModel? get currentUser => _authService.currentUser;

  Future<void> _loadDepartment() async {
    final user = currentUser;
    if (user != null) {
      try {
        final departments = await _authService.getDepartments();
        final match = departments.firstWhere(
          (d) => d.id == user.departmentId,
          orElse: () => departments.first,
        );
        if (mounted) {
          setState(() {
            _departmentName = match.name;
          });
        }
      } catch (_) {}
    }
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _onAddTaskPressed() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTaskBottomSheet(),
    );
    if (result == true && mounted) {
      setState(() {
        _myTasksRefreshTrigger++;
        // Switch to MyTasksScreen so the user sees the new task immediately.
        _currentIndex = 0;
      });
    }
  }

  Future<void> _onDownloadReportPressed() async {
    if (_isDownloadingPdf) return;
    setState(() => _isDownloadingPdf = true);
    try {
      await _reportsKey.currentState?.exportPdf();
    } finally {
      if (mounted) {
        setState(() => _isDownloadingPdf = false);
      }
    }
  }

  /// Logout confirmation dialog that clears session data and navigates to LoginScreen
  Future<void> _showLogoutConfirmationDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFDF2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.accent,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في تسجيل الخروج وإنهاء الجلسة الحالية؟',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'إلغاء',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      await _authService.logout();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildTopAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Stack(
          children: [
            // Persistent tabs body
            IndexedStack(
              index: _currentIndex,
              children: [
                MyTasksScreen(refreshTrigger: _myTasksRefreshTrigger),
                ReportsScreen(key: _reportsKey),
              ],
            ),

            // Floating Persistent Bottom Navigation Bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _buildFloatingBottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }

  /// Top AppBar matching Figma screenshots:
  /// - Right: Yanabi Al-Khair circular logo + "ينابيع الخير / Tasks" (on tab 0)
  ///   or "ينابيع الخير / Reports" (on tab 1)
  /// - Left: Rounded pill with user's department name ("قسم تقنية المعلومات") + Logout action
  PreferredSizeWidget _buildTopAppBar() {
    final subtitle = _currentIndex == 1 ? 'Reports' : 'Tasks';

    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // In RTL: Right physical side is leading/start
          // Logo + "ينابيع الخير / Tasks" or "Reports"
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppAssets.logo,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.spa_rounded,
                        color: AppColors.primary,
                        size: 22,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'ينابيع الخير',
                    style: AppTypography.headingSmall.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // In RTL: Left physical side is trailing/end
          // Department Name Rounded Pill + Logout Action Button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFDCFCE7), width: 1),
                ),
                child: Text(
                  _departmentName,
                  style: AppTypography.bodySmall.copyWith(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.primarySurfaceText,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Logout Action Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _showLogoutConfirmationDialog,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.borderLight,
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.accent,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Floating Bottom Navigation Bar matching Figma screenshots:
  /// - Right: "مهامي" tab
  /// - Center: Dynamic circular green action button:
  ///     - On "مهامي" tab (index == 0): shows "+" and opens AddTaskBottomSheet
  ///     - On "تقاريري" tab (index == 1): shows download icon and exports PDF report
  /// - Left: "تقاريري" tab
  Widget _buildFloatingBottomNavBar() {
    final isReportsTab = _currentIndex == 1;

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(35),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // 1. Right Tab in RTL: "مهامي" (index = 0)
          Expanded(
            child: InkWell(
              onTap: () => _onTabSelected(0),
              borderRadius: BorderRadius.circular(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.checklist_rtl_rounded,
                    size: 24,
                    color: _currentIndex == 0
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'مهامي',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 11.5,
                      fontWeight: _currentIndex == 0
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: _currentIndex == 0
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Center Action Button:
          //    - On tab 0: "+" to add task
          //    - On tab 1: Download icon to export PDF (disabled during generation)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: InkWell(
              onTap: isReportsTab
                  ? (_isDownloadingPdf ? null : _onDownloadReportPressed)
                  : _onAddTaskPressed,
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: (isReportsTab && _isDownloadingPdf)
                      ? AppColors.primary.withValues(alpha: 0.7)
                      : AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x400F6848),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: (isReportsTab && _isDownloadingPdf)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Icon(
                          isReportsTab
                              ? Icons.file_download_outlined
                              : Icons.add,
                          color: Colors.white,
                          size: isReportsTab ? 26 : 28,
                        ),
                ),
              ),
            ),
          ),

          // 3. Left Tab in RTL: "تقاريري" (index = 1)
          Expanded(
            child: InkWell(
              onTap: () => _onTabSelected(1),
              borderRadius: BorderRadius.circular(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    size: 24,
                    color: _currentIndex == 1
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'تقاريري',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 11.5,
                      fontWeight: _currentIndex == 1
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: _currentIndex == 1
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
