import 'package:flutter/material.dart';
import '../../auth/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Reusable Employee Selector Dropdown for Department Managers
class EmployeeSelectorDropdown extends StatelessWidget {
  final List<UserModel> employees;
  final UserModel? selectedEmployee;
  final ValueChanged<UserModel?> onEmployeeChanged;

  const EmployeeSelectorDropdown({
    super.key,
    required this.employees,
    required this.selectedEmployee,
    required this.onEmployeeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<UserModel?>(
          value: selectedEmployee,
          isExpanded: true,
          hint: Text('جميع موظفي القسم', style: AppTypography.bodySmall),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          items: [
            DropdownMenuItem<UserModel?>(
              value: null,
              child: Row(
                children: [
                  const Icon(Icons.people_outline_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text('جميع موظفي القسم (تقرير مجمع)', style: AppTypography.bodyMedium),
                ],
              ),
            ),
            ...employees.map((emp) => DropdownMenuItem<UserModel?>(
                  value: emp,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.primarySurface,
                        child: Text(
                          emp.name.substring(0, 1),
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(emp.name, style: AppTypography.bodyMedium),
                    ],
                  ),
                )),
          ],
          onChanged: onEmployeeChanged,
        ),
      ),
    );
  }
}
