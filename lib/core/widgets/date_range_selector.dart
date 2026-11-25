import 'package:flutter/material.dart';
import '../../features/reports/models/report_filter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Reusable Date Range Selector Pills (Weekly, Monthly, Yearly, Custom)
class DateRangeSelector extends StatelessWidget {
  final DateFilterType selectedType;
  final ValueChanged<DateFilterType> onTypeChanged;

  const DateRangeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: DateFilterType.values.map((type) {
          final isSelected = selectedType == type;
          return Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: ChoiceChip(
              label: Text(
                type.arabicLabel,
                style: AppTypography.labelLarge.copyWith(
                  color: isSelected ? AppColors.textOnPrimary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onSelected: (_) => onTypeChanged(type),
            ),
          );
        }).toList(),
      ),
    );
  }
}
