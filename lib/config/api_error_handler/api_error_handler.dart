import 'package:dio/dio.dart';
import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';

abstract final class ApiErrorHandler {
  static ErrorResponse<T> handleException<T>(Exception exception) {
    if (exception is! DioException) {
      return ErrorResponse<T>(ApiErrorCode.general.name);
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ErrorResponse<T>(ApiErrorCode.connectionTimeout.name);

      case DioExceptionType.connectionError:
        return ErrorResponse<T>(ApiErrorCode.noConnection.name);

      case DioExceptionType.badCertificate:
        return ErrorResponse<T>(ApiErrorCode.security.name);

      case DioExceptionType.cancel:
        return ErrorResponse<T>(ApiErrorCode.requestCancelled.name);

      case DioExceptionType.badResponse:
        return _handleStatusCode<T>(exception.response);

      case DioExceptionType.unknown:
        if (exception.response != null) {
          return _handleStatusCode<T>(exception.response);
        }

        return ErrorResponse<T>(ApiErrorCode.general.name);

      default:
        return ErrorResponse<T>(ApiErrorCode.general.name);
    }
  }

  static ErrorResponse<T> _handleStatusCode<T>(Response? response) {
    // Preserve the backend's specific error code.
    final backendCode = _extractBackendCode(response);

    if (backendCode != null) {
      return ErrorResponse<T>(backendCode);
    }

    final statusCode = response?.statusCode;

    final errorCode = switch (statusCode) {
      400 => ApiErrorCode.badRequest,
      401 => ApiErrorCode.unauthorized,
      403 => ApiErrorCode.forbidden,
      404 => ApiErrorCode.notFound,
      409 => ApiErrorCode.conflict,
      422 => ApiErrorCode.validation,
      429 => ApiErrorCode.tooManyRequests,
      500 || 502 || 503 || 504 => ApiErrorCode.serverError,
      _ => ApiErrorCode.general,
    };

    return ErrorResponse<T>(errorCode.name);
  }

  static String? _extractBackendCode(Response? response) {
    final responseData = response?.data;

    if (responseData is! Map) return null;

    final code = responseData['code'];

    if (code is String && code.trim().isNotEmpty) {
      return code.trim();
    }

    // Some APIs use "title" instead of "code".
    final title = responseData['title'];

    if (title is String && title.trim().isNotEmpty) {
      return title.trim();
    }

    return null;
  }
}
