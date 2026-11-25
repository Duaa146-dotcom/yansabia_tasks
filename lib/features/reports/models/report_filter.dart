/// Date Filter Options for Reports
enum DateFilterType {
  weekly('weekly', 'أسبوعي'),
  monthly('monthly', 'شهري'),
  yearly('yearly', 'سنوي'),
  custom('custom', 'مخصص');

  final String value;
  final String arabicLabel;

  const DateFilterType(this.value, this.arabicLabel);
}

/// Filter criteria used to aggregate reports dynamically from TaskModel
class ReportFilter {
  final DateFilterType dateFilterType;
  final DateTime startDate;
  final DateTime endDate;
  final int? userId;
  final String? userName;

  const ReportFilter({
    this.dateFilterType = DateFilterType.weekly,
    required this.startDate,
    required this.endDate,
    this.userId,
    this.userName,
  });

  /// Factory helper for standard weekly range (current week)
  factory ReportFilter.thisWeek({int? userId, String? userName}) {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday % 7));
    final end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    return ReportFilter(
      dateFilterType: DateFilterType.weekly,
      startDate: DateTime(start.year, start.month, start.day),
      endDate: end,
      userId: userId,
      userName: userName,
    );
  }

  /// Factory helper for standard monthly range
  factory ReportFilter.thisMonth({int? userId, String? userName}) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return ReportFilter(
      dateFilterType: DateFilterType.monthly,
      startDate: start,
      endDate: end,
      userId: userId,
      userName: userName,
    );
  }

  /// Factory helper for yearly range
  factory ReportFilter.thisYear({int? userId, String? userName}) {
    final now = DateTime.now();
    final start = DateTime(now.year, 1, 1);
    final end = DateTime(now.year, 12, 31, 23, 59, 59);
    return ReportFilter(
      dateFilterType: DateFilterType.yearly,
      startDate: start,
      endDate: end,
      userId: userId,
      userName: userName,
    );
  }

  ReportFilter copyWith({
    DateFilterType? dateFilterType,
    DateTime? startDate,
    DateTime? endDate,
    int? userId,
    String? userName,
  }) {
    return ReportFilter(
      dateFilterType: dateFilterType ?? this.dateFilterType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }
}
