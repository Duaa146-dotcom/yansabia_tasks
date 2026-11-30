import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/services/auth_service.dart';
import 'features/tasks/screens/main_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // إزالة الظل وجعل الخلفية شفافة
      statusBarIconBrightness:
          Brightness.dark, // جعل أيقونات الساعة والبطارية داكنة لتظهر بوضوح
    ),
  );
  // Restore saved session if rememberMe was previously selected
  final authService = LaravelAuthService();
  final savedUser = await authService.loadSavedSession();
  final initialRoute = savedUser != null ? AppRoutes.home : AppRoutes.login;

  runApp(YanabiaApp(initialRoute: initialRoute));
}

class YanabiaApp extends StatelessWidget {
  final String initialRoute;

  const YanabiaApp({super.key, this.initialRoute = AppRoutes.login});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ينابيع الخير - إدارة المهام والتقارير',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      // Arabic RTL Configuration
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Navigation & Routes
      initialRoute: initialRoute,
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.home: (context) => const MainShellScreen(),
        AppRoutes.tasks: (context) => const MainShellScreen(),
      },
    );
  }
}
