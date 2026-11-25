import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Weekly Calendar Card matching Figma screenshot pixel-for-pixel
///
/// Features:
/// - Green calendar outline icon + "الأسبوع الحالي" / week title + separator + Hijri/Month name
/// - Interactive previous/next week navigation buttons (`<` and `>`)
/// - Purely visual 7-day row (الأحد to السبت in Arabic RTL) without click interactions
/// - Today highlighted with signature dark green vertical pill with dot when inside the active week
class WeeklyCalendarCard extends StatelessWidget {
  final int weekOffset;
  final ValueChanged<int> onWeekOffsetChanged;

  const WeeklyCalendarCard({
    super.key,
    required this.weekOffset,
    required this.onWeekOffsetChanged,
  });

  static const List<String> _arabicDayNames = [
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];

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

  String _getWeekTitle(int offset) {
    if (offset == 0) return 'الأسبوع الحالي';
    if (offset == 1) return 'الأسبوع القادم';
    if (offset == -1) return 'الأسبوع السابق';
    if (offset > 1) return 'بعد $offset أسابيع';
    return 'منذ ${-offset} أسابيع';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final baseSunday = _getSundayOfWeek(
      now,
    ).add(Duration(days: weekOffset * 7));

    final weekDays = List.generate(7, (index) {
      return baseSunday.add(Duration(days: index));
    });

    final weekTitle = _getWeekTitle(weekOffset);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Row: Calendar Icon + Title + Navigation Buttons
          Row(
            children: [
              // Calendar Icon
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),

              // Title: "الأسبوع الحالي" / "الأسبوع السابق" / "الأسبوع القادم"
              Text(
                weekTitle,
                style: AppTypography.headingSmall.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),

              // Bullet dot
              const Text(
                '•',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
              const SizedBox(width: 6),

              // Gregorian Month / Year Label
              Text(
                DateFormat('MMMM yyyy', 'ar').format(baseSunday),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12.5,
                ),
              ),

              const Spacer(),

              // Week Navigation Buttons `<` `>` (only interactive controls)
              _buildNavButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'الأسبوع السابق',
                onTap: () => onWeekOffsetChanged(weekOffset - 1),
              ),
              const SizedBox(width: 8),
              _buildNavButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'الأسبوع القادم',
                onTap: () => onWeekOffsetChanged(weekOffset + 1),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 7 Days Row (الأحد - السبت in Arabic RTL) - Purely visual & non-interactive
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final date = weekDays[index];
              final isToday = _isSameDay(date, now);
              final dayName = _arabicDayNames[index];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: _buildVisualDayItem(
                    date: date,
                    dayName: dayName,
                    isToday: isToday,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  /// Purely visual day item (no GestureDetector or InkWell)
  Widget _buildVisualDayItem({
    required DateTime date,
    required String dayName,
    required bool isToday,
  }) {
    if (isToday) {
      // Prominent vertical dark green pill for today
      return Container(
        height: 74,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x330F6848),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'اليوم',
              style: AppTypography.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${date.day}',
              style: AppTypography.headingSmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 3),
            // Indicator green dot
            Container(
              width: 4.5,
              height: 4.5,
              decoration: const BoxDecoration(
                color: Color(0xFF86EFAC),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      );
    }

    // Regular non-clickable day cell
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            dayName,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
              fontSize: 11.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${date.day}',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
