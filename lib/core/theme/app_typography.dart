import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralized Arabic Typography for "ينابيع الخير"
///
/// Pixel-tuned to the Figma design using the 'Cairo' font family.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Cairo';

  /// Base Text Theme builder using Cairo
  static TextTheme get textTheme => GoogleFonts.cairoTextTheme();

  // --- Display & Headings ---
  static TextStyle displayLarge = GoogleFonts.cairo(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Main screen title (e.g. "تسجيل الدخول")
  static TextStyle loginTitle = GoogleFonts.cairo(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  /// Subtitle (e.g. "بوابة إدارة مهام وتقارير الموظفين")
  static TextStyle loginSubtitle = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static TextStyle headingLarge = GoogleFonts.cairo(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  static TextStyle headingMedium = GoogleFonts.cairo(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static TextStyle headingSmall = GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // --- Field Labels & Text ---
  static TextStyle fieldLabel = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static TextStyle fieldHint = GoogleFonts.cairo(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.4,
  );

  static TextStyle fieldInput = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // --- Body Text ---
  static TextStyle bodyLarge = GoogleFonts.cairo(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodySmall = GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  // --- Labels, Toggles & Chips ---
  static TextStyle labelLarge = GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static TextStyle labelMedium = GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle labelSmall = GoogleFonts.cairo(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    height: 1.3,
  );

  static TextStyle toggleSelected = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnPrimary,
    height: 1.3,
  );

  static TextStyle toggleUnselected = GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.toggleUnselectedText,
    height: 1.3,
  );

  // --- Buttons & Security Badges ---
  static TextStyle buttonText = GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnPrimary,
    height: 1.2,
  );

  static TextStyle securityBadgeText = GoogleFonts.cairo(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: AppColors.primarySurfaceText,
    height: 1.3,
  );

  static TextStyle supportPrompt = GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle supportLink = GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.accent,
    height: 1.4,
  );

  static TextStyle forgotPassword = GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    height: 1.4,
  );

  static TextStyle rememberMe = GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  static TextStyle badgeText = GoogleFonts.cairo(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}
