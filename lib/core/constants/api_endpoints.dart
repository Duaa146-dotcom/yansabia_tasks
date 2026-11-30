/// Centralized Laravel REST API Endpoints
///
/// Designed to easily swap mock data repositories with real Laravel API calls.
class ApiEndpoints {
  ApiEndpoints._();

  // Base URL for Laravel Sanctum REST API
  // Using user laptop IP on local Wi-Fi for testing on real mobile devices
  static const String baseUrl = 'http://192.168.1.6:8000/api/v1';

  // Auth & Profile
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String currentUser = '/auth/me';

  // Departments
  static const String departments = '/departments';
  static String departmentUsers(int departmentId) =>
      '/departments/$departmentId/users';

  // Tasks
  static const String tasks = '/tasks';
  static String taskDetails(int taskId) => '/tasks/$taskId';
  static String updateTaskStatus(int taskId) => '/tasks/$taskId/status';

  // Reports
  static const String reportsSummary = '/reports/summary';
  static const String exportReportPdf = '/reports/export-pdf';
}
