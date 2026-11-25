import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import '../constants/api_endpoints.dart';

/// Clean, Laravel REST API-ready HTTP Client
///
/// Features Bearer token authentication, standard Laravel error parsing,
/// timeout handling, and typed JSON responses.
class ApiClient {
  final http.Client _client;
  final String baseUrl;
  String? _authToken;

  ApiClient({
    http.Client? client,
    this.baseUrl = ApiEndpoints.baseUrl,
  }) : _client = client ?? http.Client();

  /// Set bearer token after successful login
  void setToken(String? token) {
    _authToken = token;
  }

  /// Get current auth headers
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// GET request
  Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: queryParams);
    return _sendRequest(() => _client.get(uri, headers: _headers));
  }

  /// POST request
  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return _sendRequest(
      () => _client.post(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// PUT / PATCH request
  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return _sendRequest(
      () => _client.put(
        uri,
        headers: _headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  /// DELETE request
  Future<dynamic> delete(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return _sendRequest(() => _client.delete(uri, headers: _headers));
  }

  /// Handles network requests and parses Laravel API standard response payloads
  Future<dynamic> _sendRequest(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn().timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw NetworkConnectionException();
    } on http.ClientException {
      throw NetworkConnectionException();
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

    final message = jsonBody is Map && jsonBody['message'] != null
        ? jsonBody['message'].toString()
        : 'حدث خطأ غير معروف (${response.statusCode})';

    switch (response.statusCode) {
      case 401:
        throw UnauthorizedException(message: message);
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
          throw ServerException(message: message, statusCode: response.statusCode);
        }
        throw ApiException(message: message, statusCode: response.statusCode, details: jsonBody);
    }
  }
}
