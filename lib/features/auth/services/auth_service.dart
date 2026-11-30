import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../models/department_model.dart';

/// Authentication Service Interface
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

  Future<UserModel?> loadSavedSession();
  Future<bool> tryAutoLogin();
  Future<void> logout();

  Future<List<UserModel>> getDepartmentEmployees(int departmentId);
  Future<List<DepartmentModel>> getDepartments();
  Future<UserModel?> getUserById(int id);
}

/// Laravel Sanctum REST API Implementation
class LaravelAuthService implements AuthService {
  static const String cachedUserKey = 'cached_user';
  static const String rememberMeKey = 'remember_me';

  // Singleton pattern
  static final LaravelAuthService _instance = LaravelAuthService._internal();
  factory LaravelAuthService() => _instance;
  LaravelAuthService._internal();

  final ApiClient _apiClient = ApiClient();
  final _authStateController = StreamController<UserModel?>.broadcast();
  UserModel? _currentUser;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null && _apiClient.authToken != null;

  @override
  Stream<UserModel?> get authStateChanges => _authStateController.stream;

  @override
  Future<UserModel> login({
    required String userName,
    required String password,
    required UserRole role,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        body: {
          'user_name': userName,
          'password': password,
          'role': role.value,
          'remember_me': rememberMe,
        },
      );

      if (response == null || response is! Map) {
        throw ApiException(message: 'استجابة غير متوقعة من الخادم');
      }

      final data = response['data'] as Map<String, dynamic>?;
      if (data == null) {
        throw ApiException(message: response['message']?.toString() ?? 'فشل تسجيل الدخول');
      }

      final token = data['token']?.toString();
      if (token == null || token.isEmpty) {
        throw ApiException(message: 'لم يتم استلام رمز المصادقة من الخادم');
      }

      // Store token
      await _apiClient.setToken(token);

      // Parse user
      final userJson = data['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userJson);

      _currentUser = user;
      _authStateController.add(user);

      // Cache session in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(rememberMeKey, rememberMe);
      if (rememberMe) {
        await prefs.setString(cachedUserKey, jsonEncode(user.toJson()));
      } else {
        await prefs.remove(cachedUserKey);
      }

      return user;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'حدث خطأ أثناء تسجيل الدخول: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await _apiClient.initToken();

      final token = _apiClient.authToken;
      if (token == null || token.isEmpty) {
        _currentUser = null;
        return null;
      }

      final rememberMe = prefs.getBool(rememberMeKey) ?? true;
      if (!rememberMe) {
        await logout();
        return null;
      }

      // Check cached user first for instant display
      final cachedJson = prefs.getString(cachedUserKey);
      if (cachedJson != null) {
        try {
          _currentUser = UserModel.fromJson(jsonDecode(cachedJson));
        } catch (_) {}
      }

      // Verify with backend /auth/me
      try {
        final response = await _apiClient.get(ApiEndpoints.currentUser);
        if (response is Map && response['data'] != null) {
          final liveUser = UserModel.fromJson(response['data'] as Map<String, dynamic>);
          _currentUser = liveUser;
          await prefs.setString(cachedUserKey, jsonEncode(liveUser.toJson()));
        }
      } catch (e) {
        // If 401, clear session
        if (e is UnauthorizedException) {
          await logout();
          return null;
        }
      }

      _authStateController.add(_currentUser);
      return _currentUser;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> tryAutoLogin() async {
    final user = await loadSavedSession();
    return user != null;
  }

  @override
  Future<void> logout() async {
    try {
      if (_apiClient.authToken != null) {
        await _apiClient.post(ApiEndpoints.logout).catchError((_) => null);
      }
    } catch (_) {}

    await _apiClient.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cachedUserKey);
    await prefs.remove(rememberMeKey);

    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  Future<List<UserModel>> getDepartmentEmployees(int departmentId) async {
    try {
      final response = await _apiClient.get(ApiEndpoints.departmentUsers(departmentId));
      if (response is Map && response['data'] is List) {
        final list = response['data'] as List;
        return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر جلب موظفي القسم: ${e.toString()}');
    }
  }

  @override
  Future<List<DepartmentModel>> getDepartments() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.departments);
      if (response is Map && response['data'] is List) {
        final list = response['data'] as List;
        return list.map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر جلب الأقسام: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getUserById(int id) async {
    if (_currentUser?.id == id) return _currentUser;
    if (_currentUser?.departmentId != null) {
      final emps = await getDepartmentEmployees(_currentUser!.departmentId);
      final match = emps.where((e) => e.id == id).toList();
      if (match.isNotEmpty) return match.first;
    }
    return null;
  }
}
