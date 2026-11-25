import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yansabia_tasks/main.dart';
import 'package:yansabia_tasks/features/auth/widgets/role_selector_toggle.dart';
import 'package:yansabia_tasks/features/auth/widgets/auth_submit_button.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('LoginScreen renders all Figma components correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const YanabiaApp());
    await tester.pumpAndSettle();

    // Verify Title & Subtitle
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('بوابة إدارة مهام وتقارير الموظفين'), findsOneWidget);

    // Verify Role Selector
    expect(find.text('موظف'), findsOneWidget);
    expect(find.text('مدير قسم'), findsOneWidget);

    // Verify Fields & Labels
    expect(find.textContaining('الرقم الوظيفي أو البريد الإلكتروني'), findsOneWidget);
    expect(find.textContaining('كلمة المرور'), findsNWidgets(2)); // Label + Forgot Password link
    expect(find.text('تذكرني على هذا الجهاز'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);

    // Verify Security badge & Support footer
    expect(find.text('اتصال آمن ومشفر بمعايير حوكمة جمعية ينابيع الخير'), findsOneWidget);
    expect(find.text('تواجه مشكلة في الدخول؟'), findsOneWidget);
    expect(find.text('تواصل مع الدعم الفني'), findsOneWidget);
  });

  testWidgets('Validates empty credentials with clear Arabic error messages', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const YanabiaApp());
    await tester.pumpAndSettle();

    // Click submit button without entering credentials
    final submitButtonFinder = find.byType(AuthSubmitButton);
    expect(submitButtonFinder, findsOneWidget);
    await tester.ensureVisible(submitButtonFinder);
    await tester.tap(submitButtonFinder);
    await tester.pumpAndSettle();

    // Verify Arabic validation messages
    expect(find.text('يرجى إدخال الرقم الوظيفي أو البريد الإلكتروني'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
  });

  testWidgets('Role selector toggles between Employee and Manager', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const YanabiaApp());
    await tester.pumpAndSettle();

    final roleToggleFinder = find.byType(RoleSelectorToggle);
    expect(roleToggleFinder, findsOneWidget);

    // Tap Manager
    await tester.tap(find.text('مدير قسم'));
    await tester.pumpAndSettle();

    // Tap Employee
    await tester.tap(find.text('موظف'));
    await tester.pumpAndSettle();
  });

  testWidgets('Logs in successfully and navigates to tasks shell', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const YanabiaApp());
    await tester.pumpAndSettle();

    // Enter valid credentials
    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(2));

    await tester.enterText(textFields.at(0), 'sara.otb');
    await tester.enterText(textFields.at(1), 'password123');
    await tester.pumpAndSettle();

    // Tap submit button
    final submitButtonFinder = find.byType(AuthSubmitButton);
    await tester.ensureVisible(submitButtonFinder);
    await tester.tap(submitButtonFinder);
    await tester.pump(); // Starts loading

    // Wait for mock service delay and navigation
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Verify Tasks Screen is displayed
    expect(find.text('مهامي اليومية'), findsOneWidget);
    expect(find.text('إجمالي المهام'), findsOneWidget);
  });
}
