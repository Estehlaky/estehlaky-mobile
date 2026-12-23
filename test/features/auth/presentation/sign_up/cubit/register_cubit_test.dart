import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/register_use_case.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_cubit.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class FakeRegisterRequestEntity extends Fake implements RegisterRequestEntity {}

void main() {
  late RegisterCubit registerCubit;
  late MockRegisterUseCase mockRegisterUseCase;

  const registerResponse = RegisterResponseEntity(
    data: null,
    success: true,
    statusCode: 201,
    message: 'Registration successful',
  );

  setUpAll(() {
    registerFallbackValue(FakeRegisterRequestEntity());
  });

  setUp(() {
    mockRegisterUseCase = MockRegisterUseCase();
    registerCubit = RegisterCubit(mockRegisterUseCase);
  });

  tearDown(() async {
    await registerCubit.close();
  });

  group('RegisterCubit', () {
    test('starts with an initial registration state', () {
      expect(registerCubit.state.register.isLoading, isFalse);
      expect(registerCubit.state.register.errorMessage, isNull);
      expect(registerCubit.state.register.data, isNull);
    });

    test('emits loading then success when registration succeeds', () async {
      when(() => mockRegisterUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<RegisterResponseEntity>(registerResponse),
      );

      final states = <RegisterState>[];
      final subscription = registerCubit.stream.listen(states.add);

      await registerCubit.register(
        email: 'user@example.com',
        password: 'secure-password',
        phone: '01012345678',
        fullName: 'Test User',
        language: 'en',
      );

      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states, hasLength(2));
      expect(states[0].register.isLoading, isTrue);
      expect(states[1].register.isLoading, isFalse);
      expect(states[1].register.data, registerResponse);
      expect(states[1].register.errorMessage, isNull);
      verify(() => mockRegisterUseCase(any())).called(1);
    });

    test('emits error when the use case returns an error', () async {
      when(() => mockRegisterUseCase(any())).thenAnswer(
        (_) async => ErrorResponse<RegisterResponseEntity>('Email is taken'),
      );

      await registerCubit.register(
        email: 'user@example.com',
        password: 'secure-password',
        phone: '01012345678',
        fullName: 'Test User',
        language: 'en',
      );

      expect(registerCubit.state.register.isLoading, isFalse);
      expect(registerCubit.state.register.errorMessage, 'Email is taken');
      expect(registerCubit.state.register.data, isNull);
    });

    test('emits error when a successful response has no data', () async {
      when(
        () => mockRegisterUseCase(any()),
      ).thenAnswer((_) async => SuccessResponse<RegisterResponseEntity>(null));

      await registerCubit.register(
        email: 'user@example.com',
        password: 'secure-password',
        phone: '01012345678',
        fullName: 'Test User',
        language: 'en',
      );

      expect(registerCubit.state.register.isLoading, isFalse);

      expect(
        registerCubit.state.register.errorMessage,
        ApiErrorCode.general.name,
      );

      expect(registerCubit.state.register.data, isNull);
    });

    test('emits error when the use case throws', () async {
      when(() => mockRegisterUseCase(any()))
          .thenThrow(Exception('Request failed'));

      await registerCubit.register(
        email: 'user@example.com',
        password: 'secure-password',
        phone: '01012345678',
        fullName: 'Test User',
        language: 'en',
      );

      expect(registerCubit.state.register.isLoading, isFalse);

      expect(
        registerCubit.state.register.errorMessage,
        ApiErrorCode.general.name,
      );

      expect(registerCubit.state.register.data, isNull);
    });

    test('passes registration details and resets state', () async {
      when(() => mockRegisterUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<RegisterResponseEntity>(registerResponse),
      );

      await registerCubit.register(
        email: 'user@example.com',
        password: 'secure-password',
        phone: '01012345678',
        fullName: 'Test User',
        language: 'ar',
      );

      final request =
          verify(() => mockRegisterUseCase(captureAny())).captured.single
              as RegisterRequestEntity;
      expect(request.email, 'user@example.com');
      expect(request.password, 'secure-password');
      expect(request.phone, '01012345678');
      expect(request.fullName, 'Test User');
      expect(request.language, 'ar');

      registerCubit.resetRegisterState();

      expect(registerCubit.state.register.isLoading, isFalse);
      expect(registerCubit.state.register.errorMessage, isNull);
      expect(registerCubit.state.register.data, isNull);
    });
  });
}
