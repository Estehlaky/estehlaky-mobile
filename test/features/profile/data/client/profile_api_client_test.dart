import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/profile/data/client/profile_api_client.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';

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
            'data': {},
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
  late ProfileApiClient apiClient;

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

    apiClient = ProfileApiClient(dio);
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('ProfileApiClient', () {
    group('getProfile', () {
      test('should send GET request and return profile response', () async {
        // Arrange
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'data': {
              'id': 'user-123',
              'email': 'hesham@example.com',
              'phone': '01012345678',
              'fullName': 'Hesham Mohamed',
              'preferredLanguage': 'ar',
              'theme': 'System',
            },
            'success': true,
            'statusCode': 200,
            'message': 'Profile retrieved successfully',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        // Act
        final result = await apiClient.getProfile();

        // Assert
        expect(adapter.requestOptions.method, 'GET');
        expect(adapter.requestOptions.path, contains(Endpoints.getProfile));

        expect(result, isA<GetProfileResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Profile retrieved successfully');

        // Verify profile data
        expect(result.data.id, 'user-123');
        expect(result.data.email, 'hesham@example.com');
        expect(result.data.phone, '01012345678');
        expect(result.data.fullName, 'Hesham Mohamed');
        expect(result.data.preferredLanguage, 'ar');
        expect(result.data.theme, 'System');
      });
    });

    group('updateProfile', () {
      test('should send PUT request with profile data in body', () async {
        // Arrange
        adapter.responseBody = ResponseBody.fromString(
          jsonEncode({
            'data': {
              'id': 'user-123',
              'email': 'hesham@example.com',
              'phone': '01012345678',
              'fullName': 'Hesham Mohamed',
              'preferredLanguage': 'ar',
              'theme': 'System',
            },
            'success': true,
            'statusCode': 200,
            'message': 'Profile updated successfully',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );

        const request = UpdateProfileRequestModel(
          fullName: 'Hesham Mohamed',
          phoneNumber: '01012345678',
          profilePictureUrl: 'https://example.com/profile.jpg',
          language: 'ar',
          deviceId: 'device-123',
        );

        // Act
        final result = await apiClient.updateProfile(request);

        // Assert
        expect(adapter.requestOptions.method, 'PUT');
        expect(adapter.requestOptions.path, contains(Endpoints.updateProfile));

        expect(adapter.requestOptions.data, {
          'fullName': 'Hesham Mohamed',
          'phoneNumber': '01012345678',
          'profilePictureUrl': 'https://example.com/profile.jpg',
          'language': 'ar',
          'deviceId': 'device-123',
        });

        expect(result, isA<UpdateProfileResponseModel>());
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Profile updated successfully');

        // Verify response data
        expect(result.data.id, 'user-123');
        expect(result.data.email, 'hesham@example.com');
        expect(result.data.phone, '01012345678');
        expect(result.data.fullName, 'Hesham Mohamed');
        expect(result.data.preferredLanguage, 'ar');
        expect(result.data.theme, 'System');
      });
    });

    group('Error handling', () {
      test('should throw DioException when server returns 400', () async {
        // Arrange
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

        // Act & Assert
        expect(() => apiClient.getProfile(), throwsA(isA<DioException>()));
      });

      test('should throw DioException when server returns 401', () async {
        // Arrange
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

        // Act & Assert
        expect(
          () => apiClient.updateProfile(
            const UpdateProfileRequestModel(
              fullName: 'Hesham Mohamed',
              phoneNumber: '01012345678',
              language: 'ar',
            ),
          ),
          throwsA(isA<DioException>()),
        );
      });

      test('should throw DioException when server returns 500', () async {
        // Arrange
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

        // Act & Assert
        expect(
          () => apiClient.changePassword(
            const ChangePasswordRequestModel(
              currentPassword: 'OldPassword123!',
              newPassword: 'NewPassword123!',
            ),
          ),
          throwsA(isA<DioException>()),
        );
      });
    });
  });
}
