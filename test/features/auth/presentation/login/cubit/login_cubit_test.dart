import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/login_use_case.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mock LoginUseCase
class MockLoginUseCase extends Mock implements LoginUseCase {}

// Fake LoginRequestEntity for Mocktail
class FakeLoginRequestEntity extends Fake implements LoginRequestEntity {}

void main() {
  late LoginCubit loginCubit;
  late MockLoginUseCase mockLoginUseCase;

  late LoginResponseEntity loginResponse;

  setUpAll(() {
    registerFallbackValue(FakeLoginRequestEntity());
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    loginCubit = LoginCubit(mockLoginUseCase);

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

  group('LoginCubit', () {
    test('initial state should be correct', () {
      expect(loginCubit.state.login.isLoading, false);
      expect(loginCubit.state.login.errorMessage, null);
      expect(loginCubit.state.login.data, null);
    });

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

      // Loading state
      expect(states[0].login.isLoading, true);

      // Success state
      expect(states[1].login.isLoading, false);
      expect(states[1].login.data, loginResponse);
      expect(states[1].login.errorMessage, null);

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

      expect(loginCubit.state.login.isLoading, false);
      expect(loginCubit.state.login.errorMessage, 'Invalid credentials');
      expect(loginCubit.state.login.data, null);
    });

    test('should emit error when login response is empty', () async {
      when(() => mockLoginUseCase(any()))
          .thenAnswer((_) async => SuccessResponse<LoginResponseEntity>(null));

      await loginCubit.login(email: 'test@example.com', password: '123456');

      expect(loginCubit.state.login.isLoading, false);
      expect(loginCubit.state.login.errorMessage, 'Login response is empty');
      expect(loginCubit.state.login.data, null);
    });

    test('should emit error when use case throws an exception', () async {
      when(() => mockLoginUseCase(any()))
          .thenThrow(Exception('Something went wrong'));

      await loginCubit.login(email: 'test@example.com', password: '123456');

      expect(loginCubit.state.login.isLoading, false);
      expect(
        loginCubit.state.login.errorMessage,
        contains('Something went wrong'),
      );
      expect(loginCubit.state.login.data, null);
    });

    test('should reset login state to initial', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.login(email: 'test@example.com', password: '123456');

      loginCubit.resetLoginState();

      expect(loginCubit.state.login.isLoading, false);
      expect(loginCubit.state.login.errorMessage, null);
      expect(loginCubit.state.login.data, null);
    });

    test('should pass correct parameters to use case', () async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await loginCubit.login(email: 'test@example.com', password: '123456');

      final captured =
          verify(() => mockLoginUseCase(captureAny())).captured.single
              as LoginRequestEntity;

      expect(captured.email, 'test@example.com');
      expect(captured.phone, null);
      expect(captured.password, '123456');
    });
  });
}
