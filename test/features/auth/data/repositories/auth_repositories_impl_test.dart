import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/device_id/device_id_services.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_request_model.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_response_model.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_data_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_user_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_data_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_user_model.dart';
import 'package:estehlaky/features/auth/data/repositories/auth_repositories_impl.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_repositories_impl_test.mocks.dart';

@GenerateMocks([AuthRemoteDataSource, SessionService, DeviceIdService])
void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockSessionService mockSessionService;
  late MockDeviceIdService mockDeviceIdService;
  late AuthRepositoryImpl repository;

  const deviceId = 'test-device-id';
  const accessToken = 'test-access-token';
  const userId = 'user-123';

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockSessionService = MockSessionService();
    mockDeviceIdService = MockDeviceIdService();
    repository = AuthRepositoryImpl(
      mockRemoteDataSource,
      mockSessionService,
      mockDeviceIdService,
    );

    when(mockDeviceIdService.getDeviceId()).thenAnswer((_) async => deviceId);
    when(mockSessionService.saveAccessToken(token: anyNamed('token')))
        .thenAnswer((_) async {});
    when(
      mockSessionService.saveUserData(
        id: anyNamed('id'),
        email: anyNamed('email'),
        phone: anyNamed('phone'),
        fullName: anyNamed('fullName'),
      ),
    ).thenAnswer((_) async {});
    when(mockSessionService.saveTwoFactorStatus(any)).thenAnswer((_) async {});
    when(mockSessionService.getToken()).thenAnswer((_) async => accessToken);
  });

  LoginResponseModel loginResponse({
    bool twoFactorRequired = false,
    String? token = accessToken,
  }) {
    return LoginResponseModel(
      success: true,
      statusCode: 200,
      message: 'Login successful',
      data: LoginDataModel(
        twoFactorRequired: twoFactorRequired,
        challenge: twoFactorRequired ? 'challenge-123' : null,
        accessToken: token,
        user: const LoginUserModel(
          id: userId,
          email: 'test@example.com',
          phone: '01000000000',
          fullName: 'Test User',
          preferredLanguage: 'en',
          theme: 'System',
        ),
      ),
    );
  }

  group('login', () {
    const params = LoginRequestEntity(
      email: 'test@example.com',
      password: 'Password@123',
    );

    test('maps request, saves session, and returns success', () async {
      when(mockRemoteDataSource.login(any))
          .thenAnswer((_) async => loginResponse());

      final result = await repository.login(params);

      expect(result, isA<SuccessResponse<LoginResponseEntity>>());
      final captured =
          verify(mockRemoteDataSource.login(captureAny)).captured.single
              as LoginRequestModel;
      expect(captured.email, params.email);
      expect(captured.phone, params.phone);
      expect(captured.password, params.password);
      expect(captured.deviceId, deviceId);
      verify(mockSessionService.saveAccessToken(token: accessToken)).called(1);
      verify(
        mockSessionService.saveUserData(
          id: userId,
          email: 'test@example.com',
          phone: '01000000000',
          fullName: 'Test User',
        ),
      ).called(1);
      verify(mockSessionService.getToken()).called(1);
      verifyNever(mockSessionService.saveTwoFactorStatus(any));
    });

    test('returns success for 2FA without saving a session', () async {
      when(mockRemoteDataSource.login(any)).thenAnswer(
        (_) async => loginResponse(twoFactorRequired: true, token: null),
      );

      final result = await repository.login(params);

      expect(result, isA<SuccessResponse<LoginResponseEntity>>());
      verifyNever(mockSessionService.saveAccessToken(token: anyNamed('token')));
      verifyNever(
        mockSessionService.saveUserData(
          id: anyNamed('id'),
          email: anyNamed('email'),
          phone: anyNamed('phone'),
          fullName: anyNamed('fullName'),
        ),
      );
    });

    test('returns error when response data is null', () async {
      when(mockRemoteDataSource.login(any)).thenAnswer(
        (_) async => const LoginResponseModel(
          data: null,
          success: false,
          statusCode: 400,
          message: 'Invalid credentials',
        ),
      );

      final result = await repository.login(params);

      expect(result, isA<ErrorResponse<LoginResponseEntity>>());
      verifyNever(mockSessionService.saveAccessToken(token: anyNamed('token')));
    });

    test('returns error for invalid login data', () async {
      when(mockRemoteDataSource.login(any))
          .thenAnswer((_) async => loginResponse(token: ''));

      final result = await repository.login(params);

      expect(result, isA<ErrorResponse<LoginResponseEntity>>());
      verifyNever(mockSessionService.saveAccessToken(token: anyNamed('token')));
    });

    test('handles remote exception', () async {
      when(mockRemoteDataSource.login(any))
          .thenThrow(Exception('Server error'));

      final result = await repository.login(params);

      expect(result, isA<ErrorResponse<LoginResponseEntity>>());
    });
  });

  group('register', () {
    const params = RegisterRequestEntity(
      email: 'test@example.com',
      password: 'Password@123',
      phone: '01000000000',
      fullName: 'Test User',
      language: 'en',
    );

    RegisterResponseModel registerResponse() {
      return RegisterResponseModel(
        success: true,
        statusCode: 200,
        message: 'Registration successful',
        data: RegisterDataModel(
          accessToken: accessToken,
          accessTokenExpiresAt: DateTime(2030),
          refreshToken: 'refresh-token',
          refreshTokenExpiresAt: DateTime(2030),
          user: const RegisterUserModel(
            id: userId,
            email: 'test@example.com',
            phone: '01000000000',
            fullName: 'Test User',
            preferredLanguage: 'en',
            theme: 'System',
          ),
        ),
      );
    }

    test('maps request, saves session, and returns success', () async {
      when(mockRemoteDataSource.register(any))
          .thenAnswer((_) async => registerResponse());

      final result = await repository.register(params);

      expect(result, isA<SuccessResponse<RegisterResponseEntity>>());
      final captured =
          verify(mockRemoteDataSource.register(captureAny)).captured.single
              as RegisterRequestModel;
      expect(captured.email, params.email);
      expect(captured.password, params.password);
      expect(captured.phone, params.phone);
      expect(captured.fullName, params.fullName);
      expect(captured.language, params.language);
      expect(captured.deviceId, deviceId);
      verify(mockSessionService.saveAccessToken(token: accessToken)).called(1);
      verify(mockSessionService.saveTwoFactorStatus(false)).called(1);
    });

    test('returns error when response data is null', () async {
      when(mockRemoteDataSource.register(any)).thenAnswer(
        (_) async => const RegisterResponseModel(
          data: null,
          success: false,
          statusCode: 400,
          message: 'Registration failed',
        ),
      );

      final result = await repository.register(params);

      expect(result, isA<ErrorResponse<RegisterResponseEntity>>());
      verifyNever(mockSessionService.saveAccessToken(token: anyNamed('token')));
    });

    test('handles remote exception', () async {
      when(mockRemoteDataSource.register(any))
          .thenThrow(Exception('Server error'));

      final result = await repository.register(params);

      expect(result, isA<ErrorResponse<RegisterResponseEntity>>());
    });
  });

  group('forgotPassword', () {
    test('returns success when API succeeds', () async {
      when(
        mockRemoteDataSource.forgotPassword(
          email: 'test@example.com',
          phone: '01000000000',
        ),
      ).thenAnswer(
        (_) async => const ForgetPasswordResponseDto(
          success: true,
          statusCode: 200,
          message: 'Email sent',
        ),
      );

      final result = await repository.forgotPassword(
        email: 'test@example.com',
        phone: '01000000000',
      );

      expect(result, isA<SuccessResponse<void>>());
    });

    test('returns error when API reports failure', () async {
      when(
        mockRemoteDataSource.forgotPassword(
          email: 'test@example.com',
          phone: null,
        ),
      ).thenAnswer(
        (_) async => const ForgetPasswordResponseDto(
          success: false,
          statusCode: 400,
          message: 'Email is not registered',
        ),
      );

      final result = await repository.forgotPassword(email: 'test@example.com');

      expect(result, isA<ErrorResponse<void>>());
    });

    test('handles remote exception', () async {
      when(
        mockRemoteDataSource.forgotPassword(
          email: 'test@example.com',
          phone: null,
        ),
      ).thenThrow(Exception('Server error'));

      final result = await repository.forgotPassword(email: 'test@example.com');

      expect(result, isA<ErrorResponse<void>>());
    });
  });

  group('resetPassword', () {
    test('returns success when API succeeds', () async {
      when(
        mockRemoteDataSource.resetPassword(
          email: 'test@example.com',
          phone: null,
          otp: '123456',
          newPassword: 'NewPassword@123',
        ),
      ).thenAnswer(
        (_) async => const ResetPasswordResponseDto(
          success: true,
          statusCode: 200,
          message: 'Password reset',
        ),
      );

      final result = await repository.resetPassword(
        email: 'test@example.com',
        otp: '123456',
        newPassword: 'NewPassword@123',
      );

      expect(result, isA<SuccessResponse<void>>());
    });

    test('returns error when API reports failure', () async {
      when(
        mockRemoteDataSource.resetPassword(
          email: 'test@example.com',
          phone: null,
          otp: '123456',
          newPassword: 'NewPassword@123',
        ),
      ).thenAnswer(
        (_) async => const ResetPasswordResponseDto(
          success: false,
          statusCode: 400,
          message: 'Invalid OTP',
        ),
      );

      final result = await repository.resetPassword(
        email: 'test@example.com',
        otp: '123456',
        newPassword: 'NewPassword@123',
      );

      expect(result, isA<ErrorResponse<void>>());
    });
  });

  group('verifyTwoFactor', () {
    const params = TwoFactorRequestEntity(
      email: 'test@example.com',
      twoFactorCode: '123456',
      challengeId: 'challenge-123',
    );

    test('maps request, saves session, and returns success', () async {
      when(mockRemoteDataSource.verifyTwoFactor(any)).thenAnswer(
        (_) async => TwoFactorResponseModel(
          success: true,
          statusCode: 200,
          message: 'Verified',
          data: loginResponse().data,
        ),
      );

      final result = await repository.verifyTwoFactor(params);

      expect(result, isA<SuccessResponse<LoginResponseEntity>>());
      final captured =
          verify(mockRemoteDataSource.verifyTwoFactor(captureAny))
                  .captured
                  .single
              as TwoFactorRequestModel;
      expect(captured.email, params.email);
      expect(captured.twoFactorCode, params.twoFactorCode);
      expect(captured.challengeId, params.challengeId);
      expect(captured.deviceId, deviceId);
      verify(mockSessionService.saveAccessToken(token: accessToken)).called(1);
      verify(mockSessionService.saveTwoFactorStatus(true)).called(1);
    });

    test('returns error when response data is null', () async {
      when(mockRemoteDataSource.verifyTwoFactor(any)).thenAnswer(
        (_) async => const TwoFactorResponseModel(
          success: false,
          statusCode: 400,
          message: 'Invalid code',
          data: null,
        ),
      );

      final result = await repository.verifyTwoFactor(params);

      expect(result, isA<ErrorResponse<LoginResponseEntity>>());
      verifyNever(mockSessionService.saveAccessToken(token: anyNamed('token')));
    });

    test('handles remote exception', () async {
      when(mockRemoteDataSource.verifyTwoFactor(any))
          .thenThrow(Exception('Server error'));

      final result = await repository.verifyTwoFactor(params);

      expect(result, isA<ErrorResponse<LoginResponseEntity>>());
    });
  });
}
