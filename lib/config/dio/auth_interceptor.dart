import 'dart:async';
import 'dart:developer';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:estehlaky/config/device_id/device_id_services.dart';
import 'package:estehlaky/config/session/session_invalidation_notifier.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/core/constant/app_constants.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_request_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_response_model.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AuthInterceptor extends QueuedInterceptor {
  final SessionService _sessionService;
  final SessionInvalidationNotifier _invalidationNotifier;
  final DeviceIdService _deviceIdService;
  final CookieJar _cookieJar;
  final Dio _refreshDio;

  Dio? _mainDio;
  Completer<bool>? _refreshCompleter;

  AuthInterceptor(
    this._sessionService,
    this._invalidationNotifier,
    this._deviceIdService,
    this._cookieJar,
    @Named(AppConstants.refreshDioName) this._refreshDio,
  );

  void setMainDio(Dio dio) {
    _mainDio = dio;
  }

  void _logRefresh(String message) {
    log(message, name: 'AuthInterceptor');
  }

  bool _isAuthEndpoint(String path) {
    return path.contains(Endpoints.login) ||
        path.contains(Endpoints.refreshToken);
  }

  // ==================== REQUEST ====================

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      options.headers[AppConstants.requestWithX] = AppConstants.httprequestxml;

      if (!_isAuthEndpoint(options.path)) {
        final token = await _sessionService.getToken();

        if (token.isNotEmpty) {
          options.headers[AppConstants.authorizationHeaderKey] =
              '${AppConstants.bearerPrefix}$token';
        }
      }

      _logRefresh('REQUEST: ${options.path}');
      _logRefresh(
        'HAS TOKEN: ${options.headers.containsKey(AppConstants.authorizationHeaderKey)}',
      );

      handler.next(options);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  // ==================== ERROR ====================

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;

    final isUnauthorized = err.response?.statusCode == 401;
    final isAuthEndpoint = _isAuthEndpoint(requestOptions.path);
    final alreadyRetried = requestOptions.extra['retry'] == true;

    final hasToken = requestOptions.headers.containsKey(
      AppConstants.authorizationHeaderKey,
    );
    debugPrint('========== API ERROR ==========');
    debugPrint('URL: ${err.requestOptions.uri}');
    debugPrint('STATUS: ${err.response?.statusCode}');
    debugPrint('REQUEST BODY: ${err.requestOptions.data}');
    debugPrint('RESPONSE BODY: ${err.response?.data}');
    debugPrint('================================');
    _logRefresh('Request failed: ${requestOptions.path}');
    _logRefresh('HTTP status: ${err.response?.statusCode}');

    if (!isUnauthorized || isAuthEndpoint || alreadyRetried || !hasToken) {
      _logRefresh('Refresh skipped.');
      return handler.next(err);
    }

    _logRefresh('401 detected. Starting refresh.');

    final refreshed = await _refreshToken();

    if (!refreshed) {
      _logRefresh('Refresh failed. Original request not retried.');
      return handler.next(err);
    }

    try {
      final newToken = await _sessionService.getToken();

      if (newToken.isEmpty) {
        return handler.next(err);
      }

      requestOptions.headers[AppConstants.authorizationHeaderKey] =
          '${AppConstants.bearerPrefix}$newToken';

      requestOptions.extra['retry'] = true;

      final dio = _mainDio;

      if (dio == null) {
        _logRefresh('Main Dio is not initialized.');
        return handler.next(err);
      }

      _logRefresh('Retrying original request.');

      final response = await dio.fetch(requestOptions);

      _logRefresh('Original request retry succeeded.');
      return handler.resolve(response);
    } on DioException catch (retryError) {
      _logRefresh(
        'Retry failed with status: ${retryError.response?.statusCode}',
      );

      return handler.next(retryError);
    } catch (e) {
      _logRefresh('Unexpected retry error: $e');
      return handler.next(err);
    }
  }

  // ==================== REFRESH TOKEN ====================

  Future<bool> _refreshToken() async {
    final existingCompleter = _refreshCompleter;

    if (existingCompleter != null) {
      _logRefresh('Waiting for ongoing refresh.');
      return existingCompleter.future;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      _logRefresh('========== REFRESH STARTED ==========');

      // 1. Get device ID.
      final deviceId = await _deviceIdService.getDeviceId();

      _logRefresh('Device ID exists: ${deviceId.isNotEmpty}');

      if (deviceId.isEmpty) {
        throw Exception('Device ID is empty.');
      }

      // 2. Check refresh cookies.
      final refreshUri = Uri.parse(
        '${Endpoints.baseUrl}${Endpoints.refreshToken}',
      );

      final cookies = await _cookieJar.loadForRequest(refreshUri);

      _logRefresh('Cookies available: ${cookies.isNotEmpty}');
      _logRefresh('Cookie count: ${cookies.length}');
      _logRefresh(
        'Refresh cookie names: ${cookies.map((cookie) => cookie.name).join(', ')}',
      );

      if (cookies.isEmpty) {
        _logRefresh('No refresh cookies available.');

        await _handleRefreshFailure();

        if (!completer.isCompleted) {
          completer.complete(false);
        }

        return false;
      }

      // 3. Prepare request.
      final request = RefreshRequestModel(deviceId: deviceId);

      // 4. Call refresh API.
      final response = await _refreshDio.post<dynamic>(
        Endpoints.refreshToken,
        data: request.toJson(),
        options: Options(
          headers: {
            AppConstants.requestWithX: AppConstants.httprequestxml,
            AppConstants.contentTypeHeaderKey: AppConstants.applicationJson,
          },
        ),
      );

      _logRefresh('Refresh HTTP status: ${response.statusCode}');
      _logRefresh('Refresh response received: ${response.data != null}');
      _logRefresh(
        'Set-Cookie received: ${response.headers.value('set-cookie') != null}',
      );

      // 5. Parse response.
      if (response.data is! Map) {
        throw Exception('Invalid refresh response format.');
      }

      final refreshResponse = RefreshResponseModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );

      _logRefresh('API success: ${refreshResponse.success}');
      _logRefresh('API message: ${refreshResponse.message}');

      if (!refreshResponse.success || refreshResponse.data == null) {
        throw Exception('Refresh API unsuccessful: ${refreshResponse.message}');
      }

      // 6. Validate new access token.
      final refreshData = refreshResponse.data!;
      final newToken = refreshData.accessToken;

      if (newToken == null || newToken.trim().isEmpty) {
        throw Exception('New access token is empty.');
      }

      _logRefresh('New access token received: true');

      // 7. Save access token and expiration dates.
      await _sessionService.updateAccessToken(
        token: newToken,
        accessTokenExpiresAt: refreshData.accessTokenExpiresAt,
        refreshTokenExpiresAt: refreshData.refreshTokenExpiresAt,
      );

      // 8. Verify saved token.
      final savedToken = await _sessionService.getToken();

      if (savedToken != newToken) {
        throw Exception('New access token was not saved correctly.');
      }

      _logRefresh('New access token saved and verified.');
      _logRefresh(
        'Access token expiration: ${refreshData.accessTokenExpiresAt}',
      );
      _logRefresh(
        'Refresh token expiration: ${refreshData.refreshTokenExpiresAt}',
      );

      _logRefresh('========== REFRESH COMPLETED ==========');

      if (!completer.isCompleted) {
        completer.complete(true);
      }

      return true;
    } catch (error, stackTrace) {
      _logRefresh('========== REFRESH FAILED ==========');
      _logRefresh('Error: $error');

      log(
        'Refresh stack trace',
        error: error,
        stackTrace: stackTrace,
        name: 'AuthInterceptor',
      );

      final statusCode = error is DioException
          ? error.response?.statusCode
          : null;

      if (error is DioException) {
        _logRefresh('Refresh HTTP error status: $statusCode');
        _logRefresh('Refresh error response: ${error.response?.data}');
      }

      if (statusCode == 401) {
        await _handleRefreshFailure();
      } else if (statusCode == 403) {
        _logRefresh(
          '403 CSRF failure: session preserved. Check X-Requested-With and allowed origin.',
        );
      } else {
        _logRefresh('Session preserved after non-authentication error.');
      }

      if (!completer.isCompleted) {
        completer.complete(false);
      }

      return false;
    } finally {
      if (identical(_refreshCompleter, completer)) {
        _refreshCompleter = null;
      }
    }
  }

  // ==================== HANDLE REFRESH FAILURE ====================

  Future<void> _handleRefreshFailure() async {
    _logRefresh('Clearing expired session.');

    await _cookieJar.deleteAll();
    await _sessionService.clearSession();

    _invalidationNotifier.notifySessionExpired();

    _logRefresh('Session invalidation notification sent.');
  }
}
