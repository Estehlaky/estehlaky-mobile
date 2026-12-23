import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/login_use_case.dart';
import 'package:estehlaky/features/auth/domain/use_cases/verify_two_factor_use_case.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mocks
class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockVerifyTwoFactorUseCase extends Mock
    implements VerifyTwoFactorUseCase {}

// Fakes
class FakeLoginRequestEntity extends Fake implements LoginRequestEntity {}

class FakeTwoFactorRequestEntity extends Fake
    implements TwoFactorRequestEntity {}

void main() {
  late LoginCubit loginCubit;
  late MockLoginUseCase mockLoginUseCase;
  late MockVerifyTwoFactorUseCase mockVerifyTwoFactorUseCase;

  late LoginResponseEntity loginResponse;

  setUpAll(() {
    registerFallbackValue(FakeLoginRequestEntity());
    registerFallbackValue(FakeTwoFactorRequestEntity());
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockVerifyTwoFactorUseCase = MockVerifyTwoFactorUseCase();

    loginCubit = LoginCubit(mockLoginUseCase, mockVerifyTwoFactorUseCase);

    loginResponse = const LoginResponseEntity(
      data: null,
      success: true,
      statusCode: 200,
      message: 'Login successful',
    );
  });

  tearDown(() async {
    await loginCubit.close();
  });

  group('LoginCubit - Initial State', () {
    test('should have correct initial state', () {
      expect(loginCubit.state.login.isLoading, isFalse);
      expect(loginCubit.state.login.errorMessage, isNull);
      expect(loginCubit.state.login.data, isNull);

      expect(loginCubit.state.verification.isLoading, isFalse);
      expect(loginCubit.state.verification.errorMessage, isNull);
      expect(loginCubit.state.verification.data, isNull);
    });
  });

  group('LoginCubit - Login', () {
    test('should emit loading then success when login succeeds', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      final states = <LoginState>[];
      final subscription = loginCubit.stream.listen(states.add);

      await loginCubit.login(email: 'test@example.com', password: '123456');

      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.length, 2);

      // Loading
      expect(states[0].login.isLoading, isTrue);
      expect(states[0].login.data, isNull);

      // Success
      expect(states[1].login.isLoading, isFalse);
      expect(states[1].login.data, loginResponse);
      expect(states[1].login.errorMessage, isNull);

      verify(() => mockLoginUseCase(any())).called(1);
    });

    test('should emit error when use case returns ErrorResponse', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => ErrorResponse<LoginResponseEntity>('Invalid credentials'),
      );

      await loginCubit.login(
        email: 'test@example.com',
        password: 'wrong-password',
      );

      expect(loginCubit.state.login.isLoading, isFalse);
      expect(loginCubit.state.login.errorMessage, 'Invalid credentials');
      expect(loginCubit.state.login.data, isNull);
    });

    test('should emit error when login response is empty', () async {
      when(() => mockLoginUseCase(any()))
          .thenAnswer((_) async => SuccessResponse<LoginResponseEntity>(null));

      await loginCubit.login(email: 'test@example.com', password: '123456');

      expect(loginCubit.state.login.isLoading, isFalse);

      expect(loginCubit.state.login.errorMessage, ApiErrorCode.general.name);

      expect(loginCubit.state.login.data, isNull);
    });

    test('should emit error when use case throws exception', () async {
      when(() => mockLoginUseCase(any()))
          .thenThrow(Exception('Something went wrong'));

      await loginCubit.login(email: 'test@example.com', password: '123456');

      expect(loginCubit.state.login.isLoading, isFalse);

      expect(loginCubit.state.login.errorMessage, ApiErrorCode.general.name);

      expect(loginCubit.state.login.data, isNull);
    });
    test('should pass correct parameters to login use case', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.login(email: 'test@example.com', password: '123456');

      final captured =
          verify(() => mockLoginUseCase(captureAny())).captured.single
              as LoginRequestEntity;

      expect(captured.email, 'test@example.com');
      expect(captured.phone, isNull);
      expect(captured.password, '123456');
    });

    test('should support phone login', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.login(
        email: null,
        phone: '01012345678',
        password: '123456',
      );

      final captured =
          verify(() => mockLoginUseCase(captureAny())).captured.single
              as LoginRequestEntity;

      expect(captured.email, isNull);
      expect(captured.phone, '01012345678');
      expect(captured.password, '123456');
    });
  });

  group('LoginCubit - Two Factor Verification', () {
    test(
      'should emit loading then success when verification succeeds',
      () async {
        when(() => mockVerifyTwoFactorUseCase(any())).thenAnswer(
          (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
        );

        final states = <LoginState>[];
        final subscription = loginCubit.stream.listen(states.add);

        await loginCubit.verifyTwoFactor(
          email: 'test@example.com',
          twoFactorCode: '123456',
          challengeId: 'challenge-123',
        );

        await Future<void>.delayed(Duration.zero);
        await subscription.cancel();

        expect(states.length, 2);

        // Loading
        expect(states[0].verification.isLoading, isTrue);
        expect(states[0].verification.data, isNull);

        // Success
        expect(states[1].verification.isLoading, isFalse);
        expect(states[1].verification.data, loginResponse);
        expect(states[1].verification.errorMessage, isNull);

        verify(() => mockVerifyTwoFactorUseCase(any())).called(1);
      },
    );

    test('should emit error when verification returns ErrorResponse', () async {
      when(() => mockVerifyTwoFactorUseCase(any())).thenAnswer(
        (_) async =>
            ErrorResponse<LoginResponseEntity>('Invalid verification code'),
      );

      await loginCubit.verifyTwoFactor(
        email: 'test@example.com',
        twoFactorCode: '000000',
        challengeId: 'challenge-123',
      );

      expect(loginCubit.state.verification.isLoading, isFalse);
      expect(
        loginCubit.state.verification.errorMessage,
        'Invalid verification code',
      );
      expect(loginCubit.state.verification.data, isNull);
    });

    test('should emit error when verification response is empty', () async {
      when(() => mockVerifyTwoFactorUseCase(any()))
          .thenAnswer((_) async => SuccessResponse<LoginResponseEntity>(null));

      await loginCubit.verifyTwoFactor(
        email: 'test@example.com',
        twoFactorCode: '123456',
        challengeId: 'challenge-123',
      );

      expect(loginCubit.state.verification.isLoading, isFalse);

      expect(
        loginCubit.state.verification.errorMessage,
        ApiErrorCode.general.name,
      );

      expect(loginCubit.state.verification.data, isNull);
    });

    test(
      'should emit error when verification use case throws exception',
      () async {
        when(() => mockVerifyTwoFactorUseCase(any()))
            .thenThrow(Exception('Verification failed'));

        await loginCubit.verifyTwoFactor(
          email: 'test@example.com',
          twoFactorCode: '123456',
          challengeId: 'challenge-123',
        );

        expect(loginCubit.state.verification.isLoading, isFalse);

        expect(
          loginCubit.state.verification.errorMessage,
          ApiErrorCode.general.name,
        );

        expect(loginCubit.state.verification.data, isNull);
      },
    );
    test('should pass correct parameters to verification use case', () async {
      when(() => mockVerifyTwoFactorUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.verifyTwoFactor(
        email: 'test@example.com',
        phone: '01012345678',
        twoFactorCode: '123456',
        challengeId: 'challenge-123',
      );

      final captured =
          verify(() => mockVerifyTwoFactorUseCase(captureAny())).captured.single
              as TwoFactorRequestEntity;

      expect(captured.email, 'test@example.com');
      expect(captured.phone, '01012345678');
      expect(captured.twoFactorCode, '123456');
      expect(captured.challengeId, 'challenge-123');
    });

    test('should support phone-based verification', () async {
      when(() => mockVerifyTwoFactorUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.verifyTwoFactor(
        email: null,
        phone: '01012345678',
        twoFactorCode: '123456',
        challengeId: 'challenge-123',
      );

      final captured =
          verify(() => mockVerifyTwoFactorUseCase(captureAny())).captured.single
              as TwoFactorRequestEntity;

      expect(captured.email, isNull);
      expect(captured.phone, '01012345678');
    });
  });

  group('LoginCubit - Reset State', () {
    test('should reset both login and verification states', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      when(() => mockVerifyTwoFactorUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      // Arrange: Set both states to success.
      await loginCubit.login(email: 'test@example.com', password: '123456');

      await loginCubit.verifyTwoFactor(
        email: 'test@example.com',
        twoFactorCode: '123456',
        challengeId: 'challenge-123',
      );

      expect(loginCubit.state.login.data, loginResponse);
      expect(loginCubit.state.verification.data, loginResponse);

      // Act
      loginCubit.resetLoginState();

      // Assert
      expect(loginCubit.state.login.isLoading, isFalse);
      expect(loginCubit.state.login.errorMessage, isNull);
      expect(loginCubit.state.login.data, isNull);

      expect(loginCubit.state.verification.isLoading, isFalse);
      expect(loginCubit.state.verification.errorMessage, isNull);
      expect(loginCubit.state.verification.data, isNull);
    });
  });
}
