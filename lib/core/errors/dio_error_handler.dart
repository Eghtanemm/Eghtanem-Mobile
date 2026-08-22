import 'package:dio/dio.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';

class DioErrorHandler {
  const DioErrorHandler._();

  static AppException fromDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final errorData = _errorData(exception.response?.data);

    if (statusCode == 422) {
      final errors = errorData?['errors'] ?? 'Validation error';
      if (errors is Map<String, dynamic>) {
        return ValidationException(errors);
      }
      return ValidationException(null, errors.toString());
    }

    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.connectionError) {
      return NetworkException('لا يوجد اتصال بالإنترنت أو الخادم لا يستجيب');
    }

    if (statusCode == 307 || statusCode == 308) {
      final location = exception.response?.headers.value('location');
      final uri = exception.requestOptions.uri;
      final detail = location == null || location.isEmpty
          ? 'HTTP $statusCode redirect from $uri (no Location header)'
          : 'HTTP $statusCode redirect from $uri → Location: $location';
      return ServerException(
        message: detail,
        statusCode: statusCode,
        dioException: exception,
      );
    }

    final message = _message(errorData, exception);

    return switch (statusCode) {
      400 => BadRequestException(message),
      401 => UnauthorizedException(message),
      403 => ForbiddenException(message),
      404 => NotFoundException(message),
      _ => ServerException(
          message: message,
          statusCode: statusCode,
          dioException: exception,
        ),
    };
  }

  static String messageFromDioException(DioException exception) {
    return fromDioException(exception).message;
  }

  static String _message(
    Map<String, dynamic>? errorData,
    DioException exception,
  ) {
    final message = errorData?['message'];
    if (message is String && message.isNotEmpty) return message;
    final inner = exception.error?.toString();
    if (inner != null && inner.isNotEmpty) {
      return '${exception.type}: $inner';
    }
    return exception.message ?? 'حدث خطأ أثناء الاتصال بالخادم';
  }

  static Map<String, dynamic>? _errorData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }
}
