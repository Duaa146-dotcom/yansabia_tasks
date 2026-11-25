import 'package:flutter/material.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Top header for authentication:
/// Displays the Yanabi foundation logo squircle with verified badge,
/// followed by the main title and subtitle.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Squircle Logo Box with Verified Badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 104,
              height: 104,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderLight, width: 1.5),
                boxShadow: AppColors.logoBoxShadow,
              ),
              child: Image.asset(
                AppAssets.logo,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Elegant fallback if image asset is loading or missing
                  return Center(
                    child: Icon(
                      Icons.spa_rounded,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
            // Verified Badge on the bottom-left corner
            Positioned(
              bottom: -4,
              left: -4,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.verified,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Screen Title: "تسجيل الدخول"
        Text(
          'تسجيل الدخول',
          style: AppTypography.loginTitle,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 6),

        // Subtitle: "بوابة إدارة مهام وتقارير الموظفين"
        Text(
          'بوابة إدارة مهام وتقارير الموظفين',
          style: AppTypography.loginSubtitle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
