import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Support footer: "تواجه مشكلة في الدخول؟ تواصل مع الدعم الفني"
class AuthSupportFooter extends StatelessWidget {
  final VoidCallback onContactSupport;

  const AuthSupportFooter({
    super.key,
    required this.onContactSupport,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          'تواجه مشكلة في الدخول؟',
          style: AppTypography.supportPrompt,
        ),
        InkWell(
          onTap: onContactSupport,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تواصل مع الدعم الفني',
                  style: AppTypography.supportLink,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.headset_mic_outlined,
                  size: 15,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
