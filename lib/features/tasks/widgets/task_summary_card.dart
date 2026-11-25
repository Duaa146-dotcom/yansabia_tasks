import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Task Completion Summary Card matching Figma screenshot pixel-for-pixel
///
/// Features:
/// - "ملخص إنجاز المهام" with trending up green icon
/// - "تم إنهاء X من Y مهمة بنجاح هذا الأسبوع" dynamic subtitle
/// - Large green 75% rate with "معدل الإنجاز"
/// - Progress bar filled proportional to completion
/// - Counters for "قيد التنفيذ" (orange dot), "مكتملة" (green dot), and "لم تبدأ" (grey dot)
class TaskSummaryCard extends StatelessWidget {
  final int totalCount;
  final int completedCount;
  final int inProgressCount;
  final int notStartedCount;
  final int completionPercentage;

  const TaskSummaryCard({
    super.key,
    required this.totalCount,
    required this.completedCount,
    required this.inProgressCount,
    required this.notStartedCount,
    required this.completionPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalCount > 0 ? (completedCount / totalCount).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          // Top Row: Title & Subtitle on Right, Large Percentage on Left
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Right Column: Title + Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.trending_up_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ملخص إنجاز المهام',
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(
                        text: 'تم إنهاء ',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                        children: [
                          TextSpan(
                            text: '$completedCount من $totalCount مهمة ',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const TextSpan(text: 'بنجاح هذا الأسبوع'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Left Column: Large Percentage + "معدل الإنجاز"
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '%',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        '$completionPercentage',
                        style: AppTypography.headingLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 32,
                          height: 0.95,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'معدل الإنجاز',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Horizontal Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              height: 8,
              width: double.infinity,
              color: const Color(0xFFE2E8F0),
              child: FractionallySizedBox(
                alignment: Alignment.centerRight,
                widthFactor: progress,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF10B981),
                        AppColors.primary,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Bottom Stats Row: قيد التنفيذ (orange), مكتملة (green), لم تبدأ (grey)
          Row(
            children: [
              // 1. In Progress
              Expanded(
                child: _buildStatusPill(
                  dotColor: const Color(0xFFEA580C),
                  label: 'قيد التنفيذ',
                  count: inProgressCount,
                ),
              ),
              const SizedBox(width: 8),

              // 2. Completed
              Expanded(
                child: _buildStatusPill(
                  dotColor: const Color(0xFF16A34A),
                  label: 'مكتملة',
                  count: completedCount,
                ),
              ),
              const SizedBox(width: 8),

              // 3. Not Started
              Expanded(
                child: _buildStatusPill(
                  dotColor: const Color(0xFF94A3B8),
                  label: 'لم تبدأ',
                  count: notStartedCount,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill({
    required Color dotColor,
    required String label,
    required int count,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
