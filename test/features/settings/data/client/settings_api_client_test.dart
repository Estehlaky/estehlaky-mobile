import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:estehlaky/features/settings/data/client/settings_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  late RequestOptions requestOptions;
  ResponseBody? responseBody;

  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;
    callCount++;

    return responseBody ??
        ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Success',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late FakeHttpClientAdapter adapter;
  late SettingsApiClient apiClient;

  const baseUrl = 'https://example.com';

  setUp(() {
    adapter = FakeHttpClientAdapter();

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {Headers.contentTypeHeader: 'application/json'},
      ),
    );

    dio.httpClientAdapter = adapter;

    apiClient = SettingsApiClient(dio);
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('SettingsApiClient', () {
    group('requestEmailConfirmation', () {
      test('should send POST request and return response model', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Confirmation email sent',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        final result = await apiClient.requestEmailConfirmation();

        expect(adapter.requestOptions.method, 'POST');
        expect(
          adapter.requestOptions.path,
          contains(Endpoints.requestEmailConfirmation),
        );

        expect(result, isA<RequestEmailConfirmationResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Confirmation email sent');
      });
    });

    group('verifyEmail', () {
      test('should send OTP in request body', () async {
        final result = await apiClient.verifyEmail(
          VerifyEmailRequestModel(otp: '123456'),
        );

        expect(adapter.requestOptions.method, 'POST');
        expect(adapter.requestOptions.path, contains(Endpoints.verifyEmail));

        expect(adapter.requestOptions.data, {'otp': '123456'});

        expect(result, isA<RequestEmailConfirmationResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
      });
    });

    group('enableTwoFactor', () {
      test('should send POST request and return response model', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Two-factor authentication enabled',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        final result = await apiClient.enableTwoFactor();

        expect(adapter.requestOptions.method, 'POST');
        expect(
          adapter.requestOptions.path,
          contains(Endpoints.enableTwoFactor),
        );

        expect(result, isA<TwoFactorActionResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Two-factor authentication enabled');
      });
    });

    group('disableTwoFactor', () {
      test('should send password in request body', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'statusCode': 200,
            'message': 'Two-factor authentication disabled',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        final result = await apiClient.disableTwoFactor(
          TwoFactorDisableRequestModel(password: 'Password123!'),
        );

        expect(adapter.requestOptions.method, 'POST');
        expect(
          adapter.requestOptions.path,
          contains(Endpoints.disableTwoFactor),
        );

        expect(adapter.requestOptions.data, {'password': 'Password123!'});

        expect(result, isA<TwoFactorActionResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Two-factor authentication disabled');
      });
    });

    group('Error handling', () {
      test('should throw DioException when server returns 400', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 400,
            'message': 'Invalid request',
          }),
          400,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(
          () => apiClient.requestEmailConfirmation(),
          throwsA(isA<DioException>()),
        );
      });

      test('should throw DioException when server returns 401', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 401,
            'message': 'Unauthorized',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(() => apiClient.enableTwoFactor(), throwsA(isA<DioException>()));
      });

      test('should throw DioException when server returns 500', () async {
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'statusCode': 500,
            'message': 'Internal server error',
          }),
          500,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        expect(
          () => apiClient.disableTwoFactor(
            TwoFactorDisableRequestModel(password: 'Password123!'),
          ),
          throwsA(isA<DioException>()),
        );
      });
    });
  });
}
