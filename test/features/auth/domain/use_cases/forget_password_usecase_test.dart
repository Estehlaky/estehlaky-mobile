import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:estehlaky/features/auth/domain/use_cases/forget_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'forget_password_usecase_test.mocks.dart';

@GenerateMocks([AuthRepositories])
void main() {
  late MockAuthRepositories mockAuthRepositories;
  late ForgetPasswordUseCase useCase;

  const tEmail = 'test@example.com';

  setUpAll(() {
    provideDummy<BaseResponse<void>>(SuccessResponse<void>(null));
  });

  setUp(() {
    mockAuthRepositories = MockAuthRepositories();
    useCase = ForgetPasswordUseCase(mockAuthRepositories);
  });

  group('ForgetPasswordUseCase Tests', () {
    test(
      'should call repository forgotPassword with email and null phone',
      () async {
        // Arrange
        when(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
            .thenAnswer((_) async => SuccessResponse<void>(null));

        // Act
        await useCase.execute(email: tEmail);

        // Assert
        verify(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
            .called(1);

        verifyNoMoreInteractions(mockAuthRepositories);
      },
    );

    test(
      'should return SuccessResponse when repository call succeeds',
      () async {
        // Arrange
        final response = SuccessResponse<void>(null);

        when(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
            .thenAnswer((_) async => response);

        // Act
        final result = await useCase.execute(email: tEmail);

        // Assert
        expect(result, isA<SuccessResponse<void>>());
        expect(result, equals(response));

        verify(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
            .called(1);

        verifyNoMoreInteractions(mockAuthRepositories);
      },
    );

    test('should return ErrorResponse when repository call fails', () async {
      // Arrange
      final response = ErrorResponse<void>('Email is not registered');

      when(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
          .thenAnswer((_) async => response);

      // Act
      final result = await useCase.execute(email: tEmail);

      // Assert
      expect(result, isA<ErrorResponse<void>>());
      expect(result, equals(response));

      verify(mockAuthRepositories.forgotPassword(email: tEmail, phone: null))
          .called(1);

      verifyNoMoreInteractions(mockAuthRepositories);
    });
  });
}
