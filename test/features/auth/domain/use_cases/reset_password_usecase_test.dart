import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:estehlaky/features/auth/domain/use_cases/reset_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'reset_password_usecase_test.mocks.dart';

@GenerateMocks([AuthRepositories])
void main() {
  late MockAuthRepositories mockAuthRepositories;
  late ResetPasswordUseCase useCase;

  const tEmail = 'test@example.com';
  const tPhone = '01000000000';
  const tOtp = '123456';
  const tNewPassword = 'NewPassword123!';

  setUpAll(() {
    provideDummy<BaseResponse<void>>(SuccessResponse<void>(null));
  });

  setUp(() {
    mockAuthRepositories = MockAuthRepositories();
    useCase = ResetPasswordUseCase(mockAuthRepositories);
  });

  group('ResetPasswordUseCase Tests', () {
    test('should call repository with email and null phone', () async {
      // Arrange
      when(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).thenAnswer((_) async => SuccessResponse<void>(null));

      // Act
      await useCase.execute(
        email: tEmail,
        otp: tOtp,
        newPassword: tNewPassword,
      );

      // Assert
      verify(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).called(1);

      verifyNoMoreInteractions(mockAuthRepositories);
    });

    test('should call repository with email and phone', () async {
      // Arrange
      when(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: tPhone,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).thenAnswer((_) async => SuccessResponse<void>(null));

      // Act
      await useCase.execute(
        email: tEmail,
        phone: tPhone,
        otp: tOtp,
        newPassword: tNewPassword,
      );

      // Assert
      verify(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: tPhone,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).called(1);

      verifyNoMoreInteractions(mockAuthRepositories);
    });

    test('should return SuccessResponse when reset succeeds', () async {
      // Arrange
      final response = SuccessResponse<void>(null);

      when(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).thenAnswer((_) async => response);

      // Act
      final result = await useCase.execute(
        email: tEmail,
        otp: tOtp,
        newPassword: tNewPassword,
      );

      // Assert
      expect(result, isA<SuccessResponse<void>>());
      expect(result, equals(response));

      verify(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).called(1);

      verifyNoMoreInteractions(mockAuthRepositories);
    });

    test('should return ErrorResponse when reset fails', () async {
      // Arrange
      final response = ErrorResponse<void>('Invalid OTP');

      when(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).thenAnswer((_) async => response);

      // Act
      final result = await useCase.execute(
        email: tEmail,
        otp: tOtp,
        newPassword: tNewPassword,
      );

      // Assert
      expect(result, isA<ErrorResponse<void>>());
      expect(result, equals(response));

      verify(
        mockAuthRepositories.resetPassword(
          email: tEmail,
          phone: null,
          otp: tOtp,
          newPassword: tNewPassword,
        ),
      ).called(1);

      verifyNoMoreInteractions(mockAuthRepositories);
    });
  });
}
