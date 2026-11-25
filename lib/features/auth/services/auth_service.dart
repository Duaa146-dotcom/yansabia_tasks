import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../models/department_model.dart';

/// Abstract Authentication Service Interface
///
/// Implemented by [MockAuthService] for current UI state and can be swapped
/// with [LaravelAuthService] using [ApiClient] without altering screen or widget code.
abstract class AuthService {
  UserModel? get currentUser;
  bool get isAuthenticated;
  Stream<UserModel?> get authStateChanges;

  Future<UserModel> login({
    required String userName,
    required String password,
    required UserRole role,
    bool rememberMe = false,
  });

  /// Reads and restores [UserModel] from SharedPreferences on startup
  Future<UserModel?> loadSavedSession();

  /// Tries auto-login from cached session
  Future<bool> tryAutoLogin();

  Future<void> logout();

  Future<List<UserModel>> getDepartmentEmployees(int departmentId);
  Future<List<DepartmentModel>> getDepartments();
  Future<UserModel?> getUserById(int id);
}

/// In-Memory Mock Implementation with realistic Yanabi Al-Khair foundation users
class MockAuthService implements AuthService {
  // Key used to store persistent user session in SharedPreferences
  static const String cachedUserKey = 'cached_user';

  // Singleton pattern for accessible shared mock state
  static final MockAuthService _instance = MockAuthService._internal();
  factory MockAuthService() => _instance;
  MockAuthService._internal();

  final _authStateController = StreamController<UserModel?>.broadcast();
  UserModel? _currentUser;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  Stream<UserModel?> get authStateChanges => _authStateController.stream;

  // Mock Departments strictly matching `department` table
  static const List<DepartmentModel> mockDepartments = [
    DepartmentModel(
      id: 1,
      name: 'قسم تقنية المعلومات',
    ),
    DepartmentModel(
      id: 2,
      name: 'قسم الرعاية الاجتماعية',
    ),
    DepartmentModel(
      id: 3,
      name: 'قسم تنمية الموارد المالية',
    ),
  ];

  // Mock Manager matching Figma screenshot identity
  static const UserModel mockManager = UserModel(
    id: 1,
    departmentId: 1,
    name: 'م. أحمد الكعبي',
    userName: 'ahmed.manager',
    jobTitle: 'مدير إدارة تقنية المعلومات',
    role: UserRole.manager,
  );

  // Mock Employees in IT Department strictly matching `users` table
  static const List<UserModel> _mockEmployees = [
    UserModel(
      id: 2,
      departmentId: 1,
      name: 'م. أحمد الكعبي',
      userName: 'ahmed.k',
      jobTitle: 'مهندس برمجيات أول',
      role: UserRole.employee,
    ),
    UserModel(
      id: 3,
      departmentId: 1,
      name: 'سارة العتيبي',
      userName: 'sara.otb',
      jobTitle: 'مهندسة برمجيات',
      role: UserRole.employee,
    ),
    UserModel(
      id: 4,
      departmentId: 1,
      name: 'خالد الدوسري',
      userName: 'khaled.d',
      jobTitle: 'أخصائي شبكات ودعم فني',
      role: UserRole.employee,
    ),
    UserModel(
      id: 5,
      departmentId: 1,
      name: 'نورة القحطاني',
      userName: 'noura.q',
      jobTitle: 'محللة نظم قواعد بيانات',
      role: UserRole.employee,
    ),
  ];

  @override
  Future<UserModel?> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(cachedUserKey);
      if (userJson != null && userJson.isNotEmpty) {
        final Map<String, dynamic> map = jsonDecode(userJson);
        _currentUser = UserModel.fromJson(map);
        _authStateController.add(_currentUser);
        return _currentUser;
      }
    } catch (e) {
      debugPrint('Failed to load saved session from SharedPreferences: $e');
    }
    return null;
  }

  @override
  Future<bool> tryAutoLogin() async {
    final user = await loadSavedSession();
    return user != null;
  }

  @override
  Future<UserModel> login({
    required String userName,
    required String password,
    required UserRole role,
    bool rememberMe = false,
  }) async {
    // Simulate slight network latency
    await Future.delayed(const Duration(milliseconds: 400));

    if (role == UserRole.manager) {
      _currentUser = mockManager;
    } else {
      // Find matching employee by user_name or default to Ahmed Al-Kaabi
      _currentUser = _mockEmployees.firstWhere(
        (u) => u.userName.toLowerCase() == userName.toLowerCase(),
        orElse: () => _mockEmployees.first,
      );
    }

    // Persist or clear session based on rememberMe flag
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString(cachedUserKey, jsonEncode(_currentUser!.toJson()));
    } else {
      await prefs.remove(cachedUserKey);
    }

    _authStateController.add(_currentUser);
    return _currentUser!;
  }

  /// Switch user role directly (convenient for UI demoing & testing)
  void switchRole(UserRole role) {
    if (role == UserRole.manager) {
      _currentUser = mockManager;
    } else {
      _currentUser = _mockEmployees[0];
    }
    _authStateController.add(_currentUser);
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(cachedUserKey);
    } catch (e) {
      debugPrint('Failed to clear cached session: $e');
    }
    _authStateController.add(null);
  }

  @override
  Future<List<UserModel>> getDepartmentEmployees(int departmentId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _mockEmployees.where((u) => u.departmentId == departmentId).toList();
  }

  @override
  Future<List<DepartmentModel>> getDepartments() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return mockDepartments;
  }

  @override
  Future<UserModel?> getUserById(int id) async {
    if (mockManager.id == id) return mockManager;
    try {
      return _mockEmployees.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }
}
