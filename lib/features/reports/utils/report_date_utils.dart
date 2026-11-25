/// Gregorian and Arabic Date Utility Helper for Reports
///
/// Formats dates purely using the Gregorian calendar in Arabic (without Hijri or clock times)
/// for weekly, monthly, yearly, and custom reports.
class ReportDateUtils {
  ReportDateUtils._();

  static const List<String> gregorianMonthsArabic = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Format weekly range string in Gregorian:
  /// e.g. "14 - 20 يناير 2026" or "28 يناير - 03 فبراير 2026"
  static String formatWeeklyRange(DateTime start, DateTime end) {
    final startDay = start.day.toString().padLeft(2, '0');
    final endDay = end.day.toString().padLeft(2, '0');
    final startMonth = gregorianMonthsArabic[start.month - 1];
    final endMonth = gregorianMonthsArabic[end.month - 1];

    if (start.year == end.year && start.month == end.month) {
      return '$startDay - $endDay $startMonth ${start.year}';
    } else if (start.year == end.year) {
      return '$startDay $startMonth - $endDay $endMonth ${start.year}';
    } else {
      return '$startDay $startMonth ${start.year} - $endDay $endMonth ${end.year}';
    }
  }

  /// Format monthly string in Gregorian:
  /// e.g. "يناير 2026"
  static String formatMonthly(DateTime date) {
    final gMonth = gregorianMonthsArabic[date.month - 1];
    return '$gMonth ${date.year}';
  }

  /// Format yearly string in Gregorian:
  /// e.g. "عام 2026"
  static String formatYearly(DateTime date) {
    return 'عام ${date.year}';
  }

  /// Format date only with Arabic month name:
  /// e.g. "20 يناير 2026"
  static String formatDateOnlyArabic(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = gregorianMonthsArabic[date.month - 1];
    return '$day $month ${date.year}';
  }

  /// Format numeric date:
  /// e.g. "2026/01/20"
  static String formatNumericDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}/$month/$day';
  }

  /// Format task date only (No clock times):
  /// e.g. "اليوم", "أمس", or "2026/01/20"
  static String formatTaskDateOnly(DateTime date) {
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.year == date.year &&
        yesterday.month == date.month &&
        yesterday.day == date.day;

    if (isToday) {
      return 'اليوم';
    } else if (isYesterday) {
      return 'أمس';
    } else {
      return formatNumericDate(date);
    }
  }

  /// Calculates the start and end of week (Sunday to Saturday)
  static ({DateTime start, DateTime end}) getWeekBoundaries(
      DateTime baseDate, int weekOffset) {
    // In Dart: Monday=1 ... Saturday=6, Sunday=7
    final weekday = baseDate.weekday;
    final daysToSubtract = weekday == 7 ? 0 : weekday;
    final currentSunday = baseDate.subtract(Duration(days: daysToSubtract));
    final weekStart = currentSunday.add(Duration(days: weekOffset * 7));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    final end =
        DateTime(weekStart.year, weekStart.month, weekStart.day + 6, 23, 59, 59);
    return (start: start, end: end);
  }

  /// Calculates the start and end of month
  static ({DateTime start, DateTime end}) getMonthBoundaries(
      DateTime baseDate, int monthOffset) {
    var year = baseDate.year;
    var month = baseDate.month + monthOffset;
    while (month < 1) {
      month += 12;
      year -= 1;
    }
    while (month > 12) {
      month -= 12;
      year += 1;
    }
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return (start: start, end: end);
  }

  /// Calculates the start and end of year
  static ({DateTime start, DateTime end}) getYearBoundaries(
      DateTime baseDate, int yearOffset) {
    final year = baseDate.year + yearOffset;
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31, 23, 59, 59);
    return (start: start, end: end);
  }
}
