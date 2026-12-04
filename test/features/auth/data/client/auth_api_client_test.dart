import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late AuthApiClient apiClient;
  late FakeHttpClientAdapter adapter;

  setUp(() {
    dio = Dio();
    adapter = FakeHttpClientAdapter();
    dio.httpClientAdapter = adapter;

    apiClient = AuthApiClient(dio);
  });

  tearDown(() {
    dio.close();
  });

  group('AuthApiClient - Forgot Password Tests', () {
    const tRequest = ForgetPasswordRequestDto(
      email: 'test@example.com',
      phone: null,
    );

    test('should send POST request with correct body and return successful response', () async {
      // Arrange
      adapter.responseData = {
        'success': true,
        'statusCode': 200,
        'message': 'Operation completed successfully.',
      };

      // Act
      final result = await apiClient.forgotPassword(tRequest);

      // Assert
      expect(adapter.lastRequest, isNotNull);
      expect(adapter.lastRequest!.method, equals('POST'));
      expect(adapter.lastRequest!.path, endsWith(Endpoints.forgetPassword));

      expect(adapter.lastRequest!.data, {
        'email': 'test@example.com',
        'phone': null,
      });

      expect(result.success, isTrue);
      expect(result.statusCode, equals(200));
      expect(result.message, equals('Operation completed successfully.'));
    });

    test('should parse unsuccessful response correctly', () async {
      // Arrange
      adapter.responseData = {
        'success': false,
        'statusCode': 400,
        'message': 'Email is not registered.',
      };

      // Act
      final result = await apiClient.forgotPassword(tRequest);

      // Assert
      expect(result.success, isFalse);
      expect(result.statusCode, equals(400));
      expect(result.message, equals('Email is not registered.'));
    });
  });

  group('AuthApiClient - Reset Password Tests', () {
    const tRequest = ResetPasswordRequestDto(
      email: 'test@example.com',
      phone: null,
      otp: '123456',
      newPassword: 'NewPassword@123',
    );

    test('should send POST request with correct body and return successful response', () async {
      // Arrange
      adapter.responseData = {
        'success': true,
        'statusCode': 200,
        'message': 'Operation completed successfully.',
      };

      // Act
      final result = await apiClient.resetPassword(tRequest);

      // Assert
      expect(adapter.lastRequest, isNotNull);
      expect(adapter.lastRequest!.method, equals('POST'));
      expect(adapter.lastRequest!.path, endsWith(Endpoints.resetPassword));

      expect(adapter.lastRequest!.data, {
        'email': 'test@example.com',
        'phone': null,
        'otp': '123456',
        'newPassword': 'NewPassword@123',
      });

      expect(result.success, isTrue);
      expect(result.statusCode, equals(200));
      expect(result.message, equals('Operation completed successfully.'));
    });

    test('should parse unsuccessful response correctly', () async {
      // Arrange
      adapter.responseData = {
        'success': false,
        'statusCode': 400,
        'message': 'Invalid OTP.',
      };

      // Act
      final result = await apiClient.resetPassword(tRequest);

      // Assert
      expect(result.success, isFalse);
      expect(result.statusCode, equals(400));
      expect(result.message, equals('Invalid OTP.'));
    });
  });
}

class FakeHttpClientAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  Map<String, dynamic> responseData = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;

    return ResponseBody.fromString(
      jsonEncode(responseData),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
