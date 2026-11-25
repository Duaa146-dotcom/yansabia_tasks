/// Centralized Laravel REST API Endpoints
///
/// Designed to easily swap mock data repositories with real Laravel API calls.
class ApiEndpoints {
  ApiEndpoints._();

  // Change this to your Laravel environment URL (e.g., http://10.0.2.2:8000/api/v1 for Android emulator)
  static const String baseUrl = 'https://api.yanabia-alkhair.org/api/v1';

  // Auth & Profile
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String currentUser = '/auth/me';

  // Departments
  static const String departments = '/departments';
  static String departmentUsers(int departmentId) => '/departments/$departmentId/users';

  // Tasks
  static const String tasks = '/tasks';
  static String taskDetails(int taskId) => '/tasks/$taskId';
  static String updateTaskStatus(int taskId) => '/tasks/$taskId/status';

  // Reports
  static const String reportsSummary = '/reports/summary';
  static const String exportReportPdf = '/reports/export-pdf';
}
