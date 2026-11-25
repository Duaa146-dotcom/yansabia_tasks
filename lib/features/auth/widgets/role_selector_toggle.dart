import 'package:flutter/material.dart';
import '../models/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Reusable Role Selector Toggle matching the Figma pill design
///
/// Features pill shape, animated selection, deep green active state,
/// and ID card / Shield icons for Employee vs Manager.
class RoleSelectorToggle extends StatelessWidget {
  final UserRole selectedRole;
  final ValueChanged<UserRole> onRoleChanged;

  const RoleSelectorToggle({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.toggleBackground,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          // In Arabic RTL, the first child appears on the right (موظف)
          Expanded(
            child: _buildRoleItem(
              role: UserRole.employee,
              title: 'موظف',
              icon: Icons.badge_outlined,
              isSelected: selectedRole == UserRole.employee,
            ),
          ),
          const SizedBox(width: 4),
          // In Arabic RTL, the second child appears on the left (مدير قسم)
          Expanded(
            child: _buildRoleItem(
              role: UserRole.manager,
              title: 'مدير قسم',
              icon: Icons.admin_panel_settings_outlined,
              isSelected: selectedRole == UserRole.manager,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleItem({
    required UserRole role,
    required String title,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onRoleChanged(role),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? AppColors.textOnPrimary : AppColors.toggleUnselectedText,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: isSelected
                    ? AppTypography.toggleSelected
                    : AppTypography.toggleUnselected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
