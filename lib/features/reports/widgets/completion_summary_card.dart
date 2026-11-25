import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Completion Summary Card matching Figma screenshot pixel-for-pixel in Arabic RTL
///
/// Displays:
/// - "ملخص الإنجاز" title with signature green bullet dot
/// - Circular gauge with checkmark (only at 100%) or trending icon (when < 100%)
/// - Completion percentage ("%96") and "معدل الإنجاز" label
/// - 3 dynamic counters: "مهمة منجزة", "قيد التنفيذ", "لم تبدأ"
class CompletionSummaryCard extends StatelessWidget {
  final int completedCount;
  final int inProgressCount;
  final int notStartedCount;
  final int totalCount;
  final int completionPercentage;

  const CompletionSummaryCard({
    super.key,
    required this.completedCount,
    required this.inProgressCount,
    required this.notStartedCount,
    required this.totalCount,
    required this.completionPercentage,
  });

  String _formatCount(int number) {
    return NumberFormat('#,###').format(number);
  }

  IconData _getIndicatorIcon() {
    if (completionPercentage >= 100) {
      return Icons.check_rounded; // Only show checkmark at 100% completion
    } else if (completionPercentage > 0) {
      return Icons.trending_up_rounded; // Progress/trend icon when < 100%
    } else {
      return Icons.hourglass_top_rounded; // Empty/start icon when 0%
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Green dot + "ملخص الإنجاز"
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ملخص الإنجاز',
                style: AppTypography.headingSmall.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 2. Middle Metric Row: Circular Gauge (on the left) & % Rate (on the right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // In RTL, first child is on the physical RIGHT
              // Completion Rate Text + Label
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'معدل الإنجاز',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '%$completionPercentage',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -1,
                      height: 1,
                    ),
                  ),
                ],
              ),

              // In RTL, second child is on the physical LEFT
              // Circular Gauge with Dynamic Icon (Checkmark ONLY at 100%)
              SizedBox(
                width: 60,
                height: 60,
                child: CustomPaint(
                  painter: _GaugePainter(
                    percentage: (completionPercentage / 100.0).clamp(0.0, 1.0),
                    trackColor: const Color(0xFFEBF5F0),
                    progressColor: AppColors.primary,
                    strokeWidth: 5.5,
                  ),
                  child: Center(
                    child: Icon(
                      _getIndicatorIcon(),
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 3. Bottom Stats Box: 3 dynamic counters in rounded light container
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDF2F7), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Right item in RTL: مهمة منجزة
                _buildStatItem(
                  count: _formatCount(completedCount),
                  label: 'مهمة منجزة',
                ),

                Container(
                  width: 1,
                  height: 32,
                  color: const Color(0xFFE2E8F0),
                ),

                // Center item: قيد التنفيذ
                _buildStatItem(
                  count: _formatCount(inProgressCount),
                  label: 'قيد التنفيذ',
                ),

                Container(
                  width: 1,
                  height: 32,
                  color: const Color(0xFFE2E8F0),
                ),

                // Left item in RTL: لم تبدأ
                _buildStatItem(
                  count: _formatCount(notStartedCount),
                  label: 'لم تبدأ',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String count,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Custom Painter for the Circular Completion Gauge
class _GaugePainter extends CustomPainter {
  final double percentage;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const _GaugePainter({
    required this.percentage,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track circle
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc (starts from top -pi/2)
    if (percentage > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * percentage;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
