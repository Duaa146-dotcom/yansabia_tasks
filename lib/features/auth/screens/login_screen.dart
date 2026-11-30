import 'package:flutter/material.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import '../widgets/widgets.dart';

/// Login Screen matching Figma pixel-for-pixel in Arabic RTL
///
/// Features:
/// - Reusable modular widgets in `lib/features/auth/widgets/` with zero inline duplicate UI
/// - Real Figma extracted palette (`#0F6848`, `#8B1D2C`, `#F8FAF9`, `#F1F5F5`)
/// - Role toggle between 'موظف' (Employee) and 'مدير قسم' (Department Manager)
/// - Strict Arabic validation for required credentials
/// - Smooth submit button loading state connected to [AuthService]
/// - Password visibility toggle and "تذكرني على هذا الجهاز"
/// - Dedicated modals for password recovery and technical support
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.employee;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  final AuthService _authService = LaravelAuthService();

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Handle Role Selection change
  void _onRoleChanged(UserRole role) {
    setState(() {
      _selectedRole = role;
    });
  }

  /// Submit Credentials to AuthService
  Future<void> _handleLogin() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _authService.login(
        userName: _userNameController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
        rememberMe: _rememberMe,
      );

      if (!mounted) return;

      // Visual feedback toast
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'أهلاً بك، ${user.name} (${user.role.arabicLabel})',
                  style: AppTypography.bodySmall.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );

      // Navigate to Home / Tasks Screen
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      String errorMsg = 'فشل تسجيل الدخول: يرجى التحقق من صحة البيانات المدخلة';
      if (e is ValidationException) {
        errorMsg = e.firstErrorMessage;
      } else if (e is ApiException) {
        errorMsg = e.message;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  errorMsg,
                  style: AppTypography.bodySmall.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Show Forgot Password Bottom Sheet
  void _showForgotPasswordSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'استعادة كلمة المرور',
                    style: AppTypography.headingSmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'وفقاً لسياسات حوكمة أمن المعلومات بجمعية ينابيع الخير، يتم استعادة كلمات المرور أو إعادة تعيينها بالتواصل المباشر مع مسؤول تقنية المعلومات أو رئيس القسم التابع له.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.alternate_email_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'it-support@yanabi.org.sa',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('حسناً، فهمت', style: AppTypography.buttonText),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show Technical Support Modal
  void _showTechnicalSupportSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.headset_mic_outlined,
                      color: AppColors.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'الدعم الفني والمساندة التقنية',
                    style: AppTypography.headingSmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'فريق الدعم الفني جاهز لمساعدتكم في حال واجهتم أي عقبة أثناء تسجيل الدخول أو استخدام التطبيق.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 16),
              _buildSupportOption(
                icon: Icons.phone_in_talk_outlined,
                title: 'الرقم الداخلي / المباشر',
                detail: '920000000 - تحويلة 404',
              ),
              const SizedBox(height: 10),
              _buildSupportOption(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'الدعم عبر المحادثة الفورية',
                detail: 'متاح من الأحد إلى الخميس (8 ص - 4 م)',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('إغلاق', style: AppTypography.buttonText),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSupportOption({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMedium),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Top Logo squircle, verified badge, title & subtitle
                  const AuthHeader(),

                  const SizedBox(height: 24),

                  // 2. Reusable Role Selector Pill (موظف / مدير قسم)
                  RoleSelectorToggle(
                    selectedRole: _selectedRole,
                    onRoleChanged: _onRoleChanged,
                  ),

                  const SizedBox(height: 20),

                  // 3. Main Form Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Field 1: User name / Email / Employee ID
                          AuthTextField(
                            label: 'اسم المستخدم',
                            hint: 'مثال: ahmed10429 أو employee47',
                            controller: _userNameController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: const Icon(
                              Icons.account_circle_outlined,
                              color: AppColors.textMuted,
                              size: 22,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'يرجى إدخال اسم المستخدم';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          // Field 2: Password
                          AuthTextField(
                            label: 'كلمة المرور',
                            hint: '••••••••••••',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              splashRadius: 18,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'يرجى إدخال كلمة المرور';
                              }
                              if (val.length < 4) {
                                return 'كلمة المرور يجب أن لا تقل عن 4 خانات';
                              }
                              return null;
                            },
                            onEditingComplete: _handleLogin,
                          ),

                          const SizedBox(height: 18),

                          // Remember Me & Forgot Password
                          AuthRememberForgotRow(
                            rememberMe: _rememberMe,
                            onRememberMeChanged: (val) {
                              setState(() => _rememberMe = val);
                            },
                            onForgotPassword: _showForgotPasswordSheet,
                          ),

                          const SizedBox(height: 24),

                          // Submit Button: "تسجيل الدخول ←"
                          AuthSubmitButton(
                            text: 'تسجيل الدخول',
                            isLoading: _isLoading,
                            onPressed: _handleLogin,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 4. Security Governance Pill Badge
                  // const AuthSecurityBadge(),

                  // const SizedBox(height: 16),

                  // 5. Help / Technical Support Footer
                  AuthSupportFooter(
                    onContactSupport: _showTechnicalSupportSheet,
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
