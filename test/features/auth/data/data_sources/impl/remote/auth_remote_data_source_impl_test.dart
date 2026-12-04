import 'package:estehlaky/features/auth/data/data_sources/impl/remote/auth_remote_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';

import 'auth_remote_data_source_impl_test.mocks.dart';

@GenerateMocks([AuthApiClient])
void main() {
  late MockAuthApiClient mockApiClient;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiClient = MockAuthApiClient();

    dataSource = AuthRemoteDataSourceImpl(apiClient: mockApiClient);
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

        when(mockApiClient.login(request)).thenAnswer((_) async => response);

        // Act
        final result = await dataSource.login(request);

        // Assert
        expect(result, equals(response));

        verify(mockApiClient.login(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      },
    );
  });

  group('AuthRemoteDataSourceImpl - Register Tests', () {
    const tRequest = RegisterRequestModel(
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

        when(mockApiClient.register(tRequest))
            .thenAnswer((_) async => response);

        // Act
        final result = await dataSource.register(tRequest);

        // Assert
        expect(result, equals(response));
        expect(result.success, isTrue);
        expect(result.statusCode, equals(200));

        verify(mockApiClient.register(tRequest)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test('should rethrow exception when register API call fails', () async {
      // Arrange
      when(mockApiClient.register(tRequest))
          .thenThrow(Exception('Server error'));

      // Act
      final call = dataSource.register(tRequest);

      // Assert
      expect(call, throwsA(isA<Exception>()));

      verify(mockApiClient.register(tRequest)).called(1);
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

        final captured = verify(mockApiClient.forgotPassword(captureAny))
            .captured
            .single;

        final request = captured as ForgetPasswordRequestDto;

        expect(request.email, equals(email));
        expect(request.phone, isNull);

        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test('should pass phone when provided', () async {
      // Arrange
      const email = 'test@example.com';
      const phone = null;

      final response = ForgetPasswordResponseDto.fromJson({
        'success': true,
        'statusCode': 200,
        'message': 'Operation completed successfully.',
      });

      when(mockApiClient.forgotPassword(any)).thenAnswer((_) async => response);

      // Act
      await dataSource.forgotPassword(email: email, phone: phone);

      // Assert
      final captured = verify(mockApiClient.forgotPassword(captureAny))
          .captured
          .single;

      final request = captured as ForgetPasswordRequestDto;

      expect(request.email, equals(email));
      expect(request.phone, equals(phone));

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

        final captured = verify(mockApiClient.resetPassword(captureAny))
            .captured
            .single;

        final request = captured as ResetPasswordRequestDto;

        expect(request.email, equals(email));
        expect(request.phone, equals(phone));
        expect(request.otp, equals(otp));
        expect(request.newPassword, equals(newPassword));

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
      final captured = verify(mockApiClient.resetPassword(captureAny))
          .captured
          .single;

      final request = captured as ResetPasswordRequestDto;

      expect(request.phone, isNull);

      verifyNoMoreInteractions(mockApiClient);
    });
  });
}
