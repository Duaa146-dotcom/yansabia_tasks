import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../models/report_filter.dart';
import '../utils/report_date_utils.dart';

/// Period Filter & Date Range Selector matching all 4 states in the Figma screenshots
/// in pure Gregorian dates and zero overflow.
///
/// States:
/// 1. أسبوعي (Weekly): < and > arrows, active week date range, "الأسبوع الحالي" badge
/// 2. شهري (Monthly): < and > arrows, active month/year, "الشهر الحالي" badge
/// 3. سنوي (Yearly): < and > arrows, active year, "السنة الحالية" badge
/// 4. مخصص (Custom): Side-by-side interactive date selector cards ("من تاريخ" & "إلى تاريخ")
class PeriodFilterSelector extends StatelessWidget {
  final DateFilterType selectedType;
  final ValueChanged<DateFilterType> onTypeChanged;

  // Offsets
  final int weekOffset;
  final int monthOffset;
  final int yearOffset;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  // Dates for labels
  final DateTime startDate;
  final DateTime endDate;

  // Custom range pickers
  final DateTime customStartDate;
  final DateTime customEndDate;
  final ValueChanged<DateTime> onCustomStartDateChanged;
  final ValueChanged<DateTime> onCustomEndDateChanged;

  const PeriodFilterSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.weekOffset,
    required this.monthOffset,
    required this.yearOffset,
    required this.onPrevious,
    required this.onNext,
    required this.startDate,
    required this.endDate,
    required this.customStartDate,
    required this.customEndDate,
    required this.onCustomStartDateChanged,
    required this.onCustomEndDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 14,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Segmented Tabs Bar (أسبوعي | شهري | سنوي | مخصص)
          _buildSegmentedTabBar(),

          const SizedBox(height: 14),

          // 2. Active Period Controls (Navigation bar or Custom side-by-side cards)
          if (selectedType == DateFilterType.custom)
            _buildCustomDateRangeSelector(context)
          else
            _buildStandardPeriodNavigator(),
        ],
      ),
    );
  }

  /// Segmented Tab Bar matching Figma (Dark green pill for active, grey background)
  Widget _buildSegmentedTabBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildTabItem(DateFilterType.weekly, 'أسبوعي'),
          _buildTabItem(DateFilterType.monthly, 'شهري'),
          _buildTabItem(DateFilterType.yearly, 'سنوي'),
          _buildTabItem(DateFilterType.custom, 'مخصص'),
        ],
      ),
    );
  }

  Widget _buildTabItem(DateFilterType type, String label) {
    final isSelected = selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTypeChanged(type),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x240F6848),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  /// Standard Navigator for Weekly, Monthly, and Yearly with overflow protection & correct RTL arrows
  Widget _buildStandardPeriodNavigator() {
    String label;
    String badgeText;

    switch (selectedType) {
      case DateFilterType.weekly:
        label = ReportDateUtils.formatWeeklyRange(startDate, endDate);
        if (weekOffset == 0) {
          badgeText = 'الأسبوع الحالي';
        } else if (weekOffset == 1) {
          badgeText = 'الأسبوع القادم';
        } else if (weekOffset > 1) {
          badgeText = 'بعد $weekOffset أسابيع';
        } else if (weekOffset == -1) {
          badgeText = 'الأسبوع السابق';
        } else {
          badgeText = 'منذ ${-weekOffset} أسابيع';
        }
        break;

      case DateFilterType.monthly:
        label = ReportDateUtils.formatMonthly(startDate);
        if (monthOffset == 0) {
          badgeText = 'الشهر الحالي';
        } else if (monthOffset == 1) {
          badgeText = 'الشهر القادم';
        } else if (monthOffset > 1) {
          badgeText = 'بعد $monthOffset أشهر';
        } else if (monthOffset == -1) {
          badgeText = 'الشهر السابق';
        } else {
          badgeText = 'منذ ${-monthOffset} أشهر';
        }
        break;

      case DateFilterType.yearly:
        label = ReportDateUtils.formatYearly(startDate);
        if (yearOffset == 0) {
          badgeText = 'السنة الحالية';
        } else if (yearOffset == 1) {
          badgeText = 'السنة القادمة';
        } else if (yearOffset > 1) {
          badgeText = 'بعد $yearOffset سنوات';
        } else if (yearOffset == -1) {
          badgeText = 'السنة السابقة';
        } else {
          badgeText = 'منذ ${-yearOffset} سنوات';
        }
        break;

      case DateFilterType.custom:
        label = '';
        badgeText = '';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // In Arabic RTL:
          // Right button (chevron_right_rounded / >) navigates BACKWARD in time (Previous)
          _buildNavArrowButton(
            icon: Icons.chevron_left_rounded,
            onTap: onPrevious,
            tooltip: 'الفترة السابقة',
          ),

          // Center: Calendar icon + Label + Badge wrapped in Flexible/Expanded to prevent any overflow
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4EA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // In Arabic RTL:
          // Left button (chevron_left_rounded / <) navigates FORWARD in time (Next)
          _buildNavArrowButton(
            icon: Icons.chevron_right_rounded,
            onTap: onNext,
            tooltip: 'الفترة التالية',
          ),
        ],
      ),
    );
  }

  Widget _buildNavArrowButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 20),
        ),
      ),
    );
  }

  /// Custom Date Range Selector (2 side-by-side interactive cards in pure Gregorian)
  Widget _buildCustomDateRangeSelector(BuildContext context) {
    return Row(
      children: [
        // 1. Right Card: من تاريخ (Start Date) with green accent
        Expanded(
          child: _buildDateCard(
            context: context,
            label: 'من تاريخ',
            dotColor: AppColors.primary,
            bottomStripeColor: AppColors.primary,
            date: customStartDate,
            onSelectDate: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: customStartDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
                currentDate: now,
                builder: (context, child) => _buildDatePickerTheme(child!),
              );
              if (picked != null) {
                onCustomStartDateChanged(picked);
              }
            },
          ),
        ),

        const SizedBox(width: 12),

        // 2. Left Card: إلى تاريخ (End Date) with burgundy accent
        Expanded(
          child: _buildDateCard(
            context: context,
            label: 'إلى تاريخ',
            dotColor: const Color(0xFF8B1D2C),
            bottomStripeColor: const Color(0xFF8B1D2C),
            date: customEndDate,
            onSelectDate: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: customEndDate.isBefore(customStartDate)
                    ? customStartDate
                    : customEndDate,
                firstDate: customStartDate,
                lastDate: DateTime(2035),
                currentDate: now,
                builder: (context, child) => _buildDatePickerTheme(child!),
              );
              if (picked != null) {
                onCustomEndDateChanged(picked);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateCard({
    required BuildContext context,
    required String label,
    required Color dotColor,
    required Color bottomStripeColor,
    required DateTime date,
    required VoidCallback onSelectDate,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelectDate,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      // Top row: Dot + Label + Calendar icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: dotColor,
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Gregorian Date Only (No Hijri)
                      Text(
                        ReportDateUtils.formatDateOnlyArabic(date),
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 2),

                      // Numeric Gregorian Date (No clock times)
                      Text(
                        ReportDateUtils.formatNumericDate(date),
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Bottom Colored Accent Stripe
                Container(height: 3.5, color: bottomStripeColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerTheme(Widget child) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          onSurface: AppColors.textPrimary,
        ),
        dialogBackgroundColor: AppColors.surface,
      ),
      child: child,
    );
  }
}
