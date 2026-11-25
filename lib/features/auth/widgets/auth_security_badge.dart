import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Security indicator badge pill: "اتصال آمن ومشفر بمعايير حوكمة جمعية ينابيع الخير"
class AuthSecurityBadge extends StatelessWidget {
  const AuthSecurityBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 15,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'اتصال آمن ومشفر بمعايير حوكمة جمعية ينابيع الخير',
              style: AppTypography.securityBadgeText,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
