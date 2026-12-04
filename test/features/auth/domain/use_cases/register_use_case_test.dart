import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:estehlaky/features/auth/domain/use_cases/register_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'register_use_case_test.mocks.dart';

@GenerateMocks([AuthRepositories])
void main() {
  late MockAuthRepositories mockAuthRepositories;
  late RegisterUseCase useCase;

  const tRequest = RegisterRequestEntity(
    email: 'test@example.com',
    password: 'Password123!',
    phone: '01000000000',
    fullName: 'Test User',
    language: 'en',
    deviceId: 'test-device-id',
  );

  const tResponse = RegisterResponseEntity(
    data: null,
    success: true,
    statusCode: 200,
    message: 'Registration successful',
  );

  setUpAll(() {
    provideDummy<BaseResponse<RegisterResponseEntity>>(
      SuccessResponse<RegisterResponseEntity>(tResponse),
    );
  });

  setUp(() {
    mockAuthRepositories = MockAuthRepositories();
    useCase = RegisterUseCase(mockAuthRepositories);
  });

  group('RegisterUseCase Tests', () {
    test('should call repository register with request params', () async {
      // Arrange
      when(mockAuthRepositories.register(tRequest)).thenAnswer(
        (_) async => SuccessResponse<RegisterResponseEntity>(tResponse),
      );

      // Act
      await useCase.call(tRequest);

      // Assert
      verify(mockAuthRepositories.register(tRequest)).called(1);
      verifyNoMoreInteractions(mockAuthRepositories);
    });

    test('should return SuccessResponse when registration succeeds', () async {
      // Arrange
      final response = SuccessResponse<RegisterResponseEntity>(tResponse);

      when(mockAuthRepositories.register(tRequest))
          .thenAnswer((_) async => response);

      // Act
      final result = await useCase.call(tRequest);

      // Assert
      expect(result, isA<SuccessResponse<RegisterResponseEntity>>());
      expect(result, equals(response));

      verify(mockAuthRepositories.register(tRequest)).called(1);
      verifyNoMoreInteractions(mockAuthRepositories);
    });

    test('should return ErrorResponse when registration fails', () async {
      // Arrange
      final response = ErrorResponse<RegisterResponseEntity>(
        'Registration failed',
      );

      when(mockAuthRepositories.register(tRequest))
          .thenAnswer((_) async => response);

      // Act
      final result = await useCase.call(tRequest);

      // Assert
      expect(result, isA<ErrorResponse<RegisterResponseEntity>>());
      expect(result, equals(response));

      verify(mockAuthRepositories.register(tRequest)).called(1);
      verifyNoMoreInteractions(mockAuthRepositories);
    });
  });
}
