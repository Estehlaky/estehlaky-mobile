import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/client/auth_refresh_api_client.dart';
import 'package:estehlaky/features/auth/data/data_sources/impl/remote/auth_remote_data_source_impl.dart';

import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';

import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';

import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
import 'package:retrofit/dio.dart';

import 'auth_remote_data_source_impl_test.mocks.dart';

@GenerateMocks([AuthApiClient, AuthRefreshApiClient, CookieJar])
void main() {
  late MockAuthApiClient mockApiClient;
  late MockAuthRefreshApiClient mockRefreshApiClient;
  late MockCookieJar mockCookieJar;

  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiClient = MockAuthApiClient();
    mockRefreshApiClient = MockAuthRefreshApiClient();
    mockCookieJar = MockCookieJar();

    dataSource = AuthRemoteDataSourceImpl(
      apiClient: mockApiClient,
      refreshApiClient: mockRefreshApiClient,
      cookieJar: mockCookieJar,
    );
  });

  group('AuthRemoteDataSourceImpl - Login Tests', () {
    test(
      'should call API client login and return LoginResponseModel',
      () async {
        // Arrange
        final request = LoginRequestModel(
          email: 'test@example.com',
          phone: null,
          password: 'Password@123',
          deviceId: 'test-device-id',
        );

        final response = LoginResponseModel.fromJson({
          'success': true,
          'statusCode': 200,
          'message': 'Login successful',
          'data': null,
        });

        when(
          mockCookieJar.loadForRequest(
            Uri.parse('https://estehlaky.runasp.net/api/v1/auth/refresh'),
          ),
        ).thenAnswer((_) async => []);

        when(mockApiClient.login(request)).thenAnswer(
          (_) async => HttpResponse(
            response,
            Response(
              requestOptions: RequestOptions(path: '/api/v1/auth/login'),
              statusCode: 200,
            ),
          ),
        );

        // Act
        final result = await dataSource.login(request);

        // Assert
        expect(result, equals(response));

        verify(mockApiClient.login(request)).called(1);
      },
    );
  });

  group('AuthRemoteDataSourceImpl - Register Tests', () {
    const request = RegisterRequestModel(
      email: 'test@example.com',
      password: 'Password@123',
      phone: '01000000000',
      fullName: 'Hesham Mohamed',
      language: 'en',
      deviceId: 'test-device-id',
    );

    test(
      'should call API client register and return RegisterResponseModel',
      () async {
        // Arrange
        final response = RegisterResponseModel.fromJson({
          'data': null,
          'success': true,
          'statusCode': 200,
          'message': 'Registration successful',
        });

        when(mockApiClient.register(request)).thenAnswer((_) async => response);

        // Act
        final result = await dataSource.register(request);

        // Assert
        expect(result, equals(response));
        expect(result.success, isTrue);
        expect(result.statusCode, equals(200));

        verify(mockApiClient.register(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test('should rethrow exception when register API call fails', () async {
      // Arrange
      when(mockApiClient.register(request))
          .thenAnswer((_) => Future.error(Exception('Server error')));

      // Act & Assert
      expect(() => dataSource.register(request), throwsA(isA<Exception>()));

      verify(mockApiClient.register(request)).called(1);
      verifyNoMoreInteractions(mockApiClient);
    });
  });

  group('AuthRemoteDataSourceImpl - Forgot Password Tests', () {
    test(
      'should create correct request and return successful response',
      () async {
        // Arrange
        const email = 'test@example.com';

        final response = ForgetPasswordResponseDto.fromJson({
          'success': true,
          'statusCode': 200,
          'message': 'Operation completed successfully.',
        });

        when(mockApiClient.forgotPassword(any))
            .thenAnswer((_) async => response);

        // Act
        final result = await dataSource.forgotPassword(email: email);

        // Assert
        expect(result, equals(response));

        final captured =
            verify(mockApiClient.forgotPassword(captureAny)).captured.single
                as ForgetPasswordRequestDto;

        expect(captured.email, equals(email));
        expect(captured.phone, isNull);

        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test('should pass phone when provided', () async {
      // Arrange
      const email = 'test@example.com';
      const phone = '01000000000';

      final response = ForgetPasswordResponseDto.fromJson({
        'success': true,
        'statusCode': 200,
        'message': 'Operation completed successfully.',
      });

      when(mockApiClient.forgotPassword(any)).thenAnswer((_) async => response);

      // Act
      await dataSource.forgotPassword(email: email, phone: phone);

      // Assert
      final captured =
          verify(mockApiClient.forgotPassword(captureAny)).captured.single
              as ForgetPasswordRequestDto;

      expect(captured.email, equals(email));
      expect(captured.phone, equals(phone));

      verifyNoMoreInteractions(mockApiClient);
    });
  });

  group('AuthRemoteDataSourceImpl - Reset Password Tests', () {
    test(
      'should create correct request and return successful response',
      () async {
        // Arrange
        const email = 'test@example.com';
        const phone = '01000000000';
        const otp = '123456';
        const newPassword = 'NewPassword@123';

        final response = ResetPasswordResponseDto.fromJson({
          'success': true,
          'statusCode': 200,
          'message': 'Operation completed successfully.',
        });

        when(mockApiClient.resetPassword(any))
            .thenAnswer((_) async => response);

        // Act
        final result = await dataSource.resetPassword(
          email: email,
          phone: phone,
          otp: otp,
          newPassword: newPassword,
        );

        // Assert
        expect(result, equals(response));

        final captured =
            verify(mockApiClient.resetPassword(captureAny)).captured.single
                as ResetPasswordRequestDto;

        expect(captured.email, equals(email));
        expect(captured.phone, equals(phone));
        expect(captured.otp, equals(otp));
        expect(captured.newPassword, equals(newPassword));

        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test('should support null phone', () async {
      // Arrange
      final response = ResetPasswordResponseDto.fromJson({
        'success': true,
        'statusCode': 200,
        'message': 'Operation completed successfully.',
      });

      when(mockApiClient.resetPassword(any)).thenAnswer((_) async => response);

      // Act
      await dataSource.resetPassword(
        email: 'test@example.com',
        phone: null,
        otp: '123456',
        newPassword: 'NewPassword@123',
      );

      // Assert
      final captured =
          verify(mockApiClient.resetPassword(captureAny)).captured.single
              as ResetPasswordRequestDto;

      expect(captured.phone, isNull);

      verifyNoMoreInteractions(mockApiClient);
    });
  });
}
