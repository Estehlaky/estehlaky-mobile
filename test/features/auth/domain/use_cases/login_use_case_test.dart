import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:estehlaky/features/auth/domain/use_cases/login_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mock Repository
class MockAuthRepositories extends Mock implements AuthRepositories {}

void main() {
  late LoginUseCase loginUseCase;
  late MockAuthRepositories mockAuthRepositories;
  late LoginRequestEntity loginParams;
  late BaseResponse<LoginResponseEntity> expectedResponse;

  setUp(() {
    mockAuthRepositories = MockAuthRepositories();
    loginUseCase = LoginUseCase(mockAuthRepositories);

    loginParams = LoginRequestEntity(
      email: 'test@example.com',
      phone: null,
      password: '123456',
    );

    final loginResponseEntity = LoginResponseEntity(
      data: null,
      success: true,
      statusCode: 200,
      message: 'Login successful',
    );

    expectedResponse = SuccessResponse<LoginResponseEntity>(
      loginResponseEntity,
    );
  });

  group('LoginUseCase', () {
    test('should call login from repository with correct parameters', () async {
      when(() => mockAuthRepositories.login(loginParams))
          .thenAnswer((_) async => expectedResponse);

      await loginUseCase(loginParams);

      verify(() => mockAuthRepositories.login(loginParams)).called(1);
    });

    test('should return the response from repository', () async {
      when(() => mockAuthRepositories.login(loginParams))
          .thenAnswer((_) async => expectedResponse);

      final result = await loginUseCase(loginParams);

      expect(result, same(expectedResponse));
    });

    test('should propagate repository exceptions', () async {
      when(() => mockAuthRepositories.login(loginParams))
          .thenThrow(Exception('Login failed'));

      expect(() => loginUseCase(loginParams), throwsA(isA<Exception>()));
    });
  });
}
