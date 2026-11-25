/// Custom Exception Hierarchy for Laravel REST API Integration
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  ApiException({required this.message, this.statusCode, this.details});

  @override
  String toString() => 'ApiException(code: $statusCode, message: $message)';
}

/// Laravel Validation Error (HTTP 422 Unprocessable Entity)
class ValidationException extends ApiException {
  final Map<String, List<String>> errors;

  ValidationException({
    required super.message,
    required this.errors,
    super.statusCode = 422,
  });

  String get firstErrorMessage {
    if (errors.isNotEmpty && errors.values.first.isNotEmpty) {
      return errors.values.first.first;
    }
    return message;
  }
}

/// HTTP 401 Unauthorized
class UnauthorizedException extends ApiException {
  UnauthorizedException({super.message = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً', super.statusCode = 401});
}

/// HTTP 403 Forbidden
class ForbiddenException extends ApiException {
  ForbiddenException({super.message = 'ليس لديك صلاحية لتنفيذ هذا الإجراء', super.statusCode = 403});
}

/// HTTP 404 Not Found
class NotFoundException extends ApiException {
  NotFoundException({super.message = 'العنصر المطلوب غير موجود', super.statusCode = 404});
}

/// HTTP 500+ Internal Server Error
class ServerException extends ApiException {
  ServerException({super.message = 'حدث خطأ في الخادم، يرجى المحاولة لاحقاً', super.statusCode = 500});
}

/// Network Connection Error
class NetworkConnectionException extends ApiException {
  NetworkConnectionException({super.message = 'يرجى التحقق من اتصالك بالإنترنت'});
}
