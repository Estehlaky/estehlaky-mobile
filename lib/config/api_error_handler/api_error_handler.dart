import 'package:dio/dio.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/core/constant/app_strings.dart';

abstract final class ApiErrorHandler {
  static ErrorResponse<T> handleException<T>(Exception exception) {
    if (exception is! DioException) {
      return ErrorResponse<T>(AppStrings.generalErrorMessage);
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ErrorResponse<T>(AppStrings.connectionErrorMessage);

      case DioExceptionType.connectionError:
        return ErrorResponse<T>(AppStrings.noConnectionErrorMessage);

      case DioExceptionType.badCertificate:
        return ErrorResponse<T>(AppStrings.securityErrorMessage);

      case DioExceptionType.cancel:
        return ErrorResponse<T>(AppStrings.cancelErrorMessage);

      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        if (exception.response != null) {
          return _handleStatusCode<T>(exception.response!);
        }
        return ErrorResponse<T>(AppStrings.generalErrorMessage);

      default:
        return ErrorResponse<T>(AppStrings.generalErrorMessage);
    }
  }

  static ErrorResponse<T> _handleStatusCode<T>(Response response) {
    final statusCode = response.statusCode;
    final data = response.data;

    String serverMessage = '';

    if (data is Map) {
      serverMessage =
          (data['detail'] ??
                  data['message'] ??
                  data['code'] ??
                  data['title'] ??
                  '')
              .toString();
    }

    if (serverMessage.isNotEmpty) {
      return ErrorResponse<T>(serverMessage);
    }

    final fallbackMessage = switch (statusCode) {
      400 => AppStrings.code400Message,
      401 => AppStrings.code401Message,
      403 => AppStrings.code403Message,
      404 => AppStrings.code404Message,
      409 => AppStrings.code409Message,
      422 => AppStrings.code422Message,
      429 => AppStrings.code429Message,
      500 || 502 || 503 || 504 => AppStrings.code500sMessage,
      _ => AppStrings.generalErrorMessage,
    };

    return ErrorResponse<T>(fallbackMessage);
  }
}
