import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/models/user_model.dart';

/// Manager Employee Selector Bar on Reports Screen matching Figma design in Arabic RTL
///
/// Features:
/// - Department badge/label ("قسم تقنية المعلومات")
/// - Quick pill/card for the manager themselves ("م. أحمد الكعبي (أنا) - مدير القسم")
/// - Selectable employee cards/pills for employees in manager's department
class ManagerEmployeeSelector extends StatelessWidget {
  final UserModel manager;
  final List<UserModel> departmentEmployees;
  final UserModel selectedTargetUser;
  final ValueChanged<UserModel> onTargetUserChanged;
  final String departmentName;

  const ManagerEmployeeSelector({
    super.key,
    required this.manager,
    required this.departmentEmployees,
    required this.selectedTargetUser,
    required this.onTargetUserChanged,
    this.departmentName = 'قسم تقنية المعلومات',
  });

  @override
  Widget build(BuildContext context) {
    // Combine manager option at the beginning followed by department employees (avoiding duplicate manager ID)
    final allTargets = <UserModel>[
      manager,
      ...departmentEmployees.where((u) => u.id != manager.id),
    ];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Row: "عرض تقارير:" + Department badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFDCFCE7)),
                    ),
                    child: const Icon(
                      Icons.manage_accounts_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'عرض تقارير:',
                    style: AppTypography.headingSmall.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              // Container(
              //   padding:
              //       const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: AppColors.primarySurface,
              //     borderRadius: BorderRadius.circular(14),
              //     border: Border.all(color: const Color(0xFFDCFCE7), width: 1),
              //   ),
              //   child: Text(
              //     departmentName,
              //     style: TextStyle(
              //       fontFamily: AppTypography.fontFamily,
              //       color: AppColors.primarySurfaceText,
              //       fontSize: 11,
              //       fontWeight: FontWeight.w700,
              //     ),
              //   ),
              // ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. Horizontal Scrollable List of Target User Cards/Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: allTargets.map((user) {
                final isSelected = user.id == selectedTargetUser.id;
                final isManagerSelf = user.id == manager.id;

                final displayName = isManagerSelf
                    ? '${user.name} (أنا)'
                    : user.name;
                final subtitle = isManagerSelf ? 'مدير القسم' : user.jobTitle;

                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTargetUserChanged(user),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFFF8FAF9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                          boxShadow: isSelected
                              ? const [
                                  BoxShadow(
                                    color: Color(0x280F6848),
                                    blurRadius: 8,
                                    offset: Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Initial Avatar
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: isSelected
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : AppColors.primarySurface,
                              child: Text(
                                user.name.isNotEmpty
                                    ? user.name.substring(0, 1)
                                    : 'م',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // User Info
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  displayName,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.85)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
