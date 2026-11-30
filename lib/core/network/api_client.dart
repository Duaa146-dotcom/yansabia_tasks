import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_endpoints.dart';
import 'api_exception.dart';

/// Centralized Laravel REST API HTTP Client
///
/// Features Bearer token authentication stored in SharedPreferences,
/// auto token attachment, standard Laravel response decoding, and robust Arabic exception handling.
class ApiClient {
  static const String tokenKey = 'sanctum_auth_token';

  // Singleton instance
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal() : _client = http.Client();

  final http.Client _client;
  String _baseUrl = ApiEndpoints.baseUrl;
  String? _authToken;

  String get baseUrl => _baseUrl;
  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  String? get authToken => _authToken;

  /// Initialize token from persistent storage (SharedPreferences)
  Future<String?> initToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString(tokenKey);
    return _authToken;
  }

  /// Store or clear bearer token
  Future<void> setToken(String? token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    if (token != null && token.isNotEmpty) {
      await prefs.setString(tokenKey, token);
    } else {
      await prefs.remove(tokenKey);
    }
  }

  /// Get current auth and content-type headers
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        if (_authToken != null && _authToken!.isNotEmpty)
          'Authorization': 'Bearer $_authToken',
      };

  /// GET request
  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    Map<String, String>? stringParams;
    if (queryParams != null) {
      stringParams = queryParams.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      )..removeWhere((_, value) => value.isEmpty);
    }

    final uri = Uri.parse('$_baseUrl$endpoint').replace(queryParameters: stringParams);
    return _sendRequest(() => _client.get(uri, headers: _headers));
  }

  /// POST request
  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _sendRequest(
      () => _client.post(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// PUT request
  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _sendRequest(
      () => _client.put(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// PATCH request
  Future<dynamic> patch(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _sendRequest(
      () => _client.patch(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// DELETE request
  Future<dynamic> delete(String endpoint) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    return _sendRequest(() => _client.delete(uri, headers: _headers));
  }

  /// Handles network requests and parses Laravel API standard response payloads
  Future<dynamic> _sendRequest(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn().timeout(const Duration(seconds: 15));
      return _processResponse(response);
    } on SocketException {
      throw NetworkConnectionException(
        message: 'تعذر الاتصال بالخادم. يرجى التحقق من اتصال الشبكة (Wi-Fi) وإعدادات الخادم.',
      );
    } on http.ClientException {
      throw NetworkConnectionException(
        message: 'فشل الاتصال بالخادم. يرجى التأكد من تشغيل الخادم وتطابق عنوان IP.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'حدث خطأ غير متوقع: ${e.toString()}');
    }
  }

  dynamic _processResponse(http.Response response) {
    dynamic jsonBody;
    try {
      jsonBody = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      jsonBody = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    // Extract Arabic or custom message from Laravel response
    String message = 'حدث خطأ غير معروف (${response.statusCode})';
    if (jsonBody is Map) {
      if (jsonBody['message'] != null && jsonBody['message'].toString().trim().isNotEmpty) {
        message = jsonBody['message'].toString();
      }
    }

    switch (response.statusCode) {
      case 401:
        // Clear token on 401
        _authToken = null;
        SharedPreferences.getInstance().then((prefs) => prefs.remove(tokenKey));
        throw UnauthorizedException(
          message: message == 'Unauthenticated.'
              ? 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً'
              : message,
        );
      case 403:
        throw ForbiddenException(message: message);
      case 404:
        throw NotFoundException(message: message);
      case 422:
        final validationErrors = <String, List<String>>{};
        if (jsonBody is Map && jsonBody['errors'] is Map) {
          (jsonBody['errors'] as Map).forEach((key, val) {
            if (val is List) {
              validationErrors[key.toString()] = val.map((e) => e.toString()).toList();
            }
          });
        }
        throw ValidationException(message: message, errors: validationErrors);
      default:
        if (response.statusCode >= 500) {
          throw ServerException(
            message: 'خطأ في الخادم ($message)',
            statusCode: response.statusCode,
          );
        }
        throw ApiException(
          message: message,
          statusCode: response.statusCode,
          details: jsonBody,
        );
    }
  }
}
