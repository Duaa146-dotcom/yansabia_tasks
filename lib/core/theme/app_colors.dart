import 'package:flutter/material.dart';

/// Centralized Color Tokens for "ينابيع الخير" (Yanabi Al-Khair Foundation)
///
/// Features the real Figma palette: deep forest green brand identity rooted in Islamic
/// charity aesthetics, paired with logo-matched burgundy accent, ultra-soft neutral
/// backgrounds, and crisp semantic status tokens.
class AppColors {
  AppColors._();

  // --- Brand Identity: Green Palette (Extracted from Figma) ---
  /// Primary signature deep forest green (#0F6848)
  static const Color primary = Color(0xFF0F6848);
  /// Slightly lighter primary for active states & highlights (#158058)
  static const Color primaryLight = Color(0xFF158058);
  /// Deeper dark green for pressed states & containers (#0A4D35)
  static const Color primaryDark = Color(0xFF0A4D35);
  /// Ultra-light tinted mint green for security badges, chip backgrounds (#EBF5F0)
  static const Color primarySurface = Color(0xFFEBF5F0);
  /// Darker green for security badge text (#1E4D38)
  static const Color primarySurfaceText = Color(0xFF1E4D38);

  // --- Brand Accent: Foundation Burgundy / Crimson (Matches Logo Crescent & Support link) ---
  /// Foundation logo crescent & technical support accent (#8B1D2C)
  static const Color accent = Color(0xFF8B1D2C);
  static const Color accentLight = Color(0xFFFDF2F2);

  // --- Neutral & Background Palette ---
  /// Main scaffold background: ultra-soft clean tinted neutral (#F8FAF9)
  static const Color background = Color(0xFFF8FAF9);
  /// Card and modal sheet surface: pure white (#FFFFFF)
  static const Color surface = Color(0xFFFFFFFF);
  /// Secondary surface (inputs, toggle bars, search fields) (#F1F5F5)
  static const Color surfaceMuted = Color(0xFFF1F5F5);
  /// Unselected toggle bar background (#EBF0F0)
  static const Color toggleBackground = Color(0xFFEBF0F0);

  // --- Text & Typography Colors ---
  /// Primary text: high-contrast dark slate (#1E293B)
  static const Color textPrimary = Color(0xFF1E293B);
  /// Secondary text: subtle slate for labels, descriptions, subtitles (#64748B)
  static const Color textSecondary = Color(0xFF64748B);
  /// Tertiary text: placeholder, hints, timestamps (#94A3B8)
  static const Color textMuted = Color(0xFF94A3B8);
  /// Text on dark primary backgrounds (#FFFFFF)
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  /// Unselected toggle text (#334155)
  static const Color toggleUnselectedText = Color(0xFF334155);

  // --- Borders & Dividers ---
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFEDF2F7);

  // --- Required Asterisk & Error State ---
  static const Color requiredAsterisk = Color(0xFFDC2626);
  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);

  // --- Semantic Task Status Colors ---
  /// مكتملة (Completed)
  static const Color statusCompleted = Color(0xFF16A34A);
  static const Color statusCompletedBg = Color(0xFFDCFCE7);

  /// قيد التنفيذ (In Progress)
  static const Color statusInProgress = Color(0xFFEA580C);
  static const Color statusInProgressBg = Color(0xFFFFEDD5);

  /// لم تبدأ (Not Started)
  static const Color statusNotStarted = Color(0xFF64748B);
  static const Color statusNotStartedBg = Color(0xFFF1F5F9);

  // --- Semantic Task Priority Colors ---
  /// عالي (High)
  static const Color priorityHigh = Color(0xFFDC2626);
  static const Color priorityHighBg = Color(0xFFFEE2E2);

  /// متوسط (Medium)
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityMediumBg = Color(0xFFFEF3C7);

  /// منخفض (Low)
  static const Color priorityLow = Color(0xFF059669);
  static const Color priorityLowBg = Color(0xFFD1FAE5);

  // --- Role Badges ---
  /// مدير قسم (Department Manager)
  static const Color roleManager = Color(0xFF0F6848);
  static const Color roleManagerBg = Color(0xFFEBF5F0);

  /// موظف (Employee)
  static const Color roleEmployee = Color(0xFF2563EB);
  static const Color roleEmployeeBg = Color(0xFFEFF6FF);

  // --- Shadows ---
  static const Color shadow = Color(0x0A000000);
  static const Color modalBarrier = Color(0x66000000);

  /// Figma card drop shadow
  static List<BoxShadow> get cardShadow => const [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Figma primary button shadow
  static List<BoxShadow> get buttonShadow => const [
    BoxShadow(
      color: Color(0x280F6848),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  /// Logo box subtle shadow
  static List<BoxShadow> get logoBoxShadow => const [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];
}
