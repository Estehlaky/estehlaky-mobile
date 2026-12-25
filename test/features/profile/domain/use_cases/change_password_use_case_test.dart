import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:estehlaky/features/profile/domain/use_cases/change_password_use_case.dart';

import 'change_password_use_case_test.mocks.dart';

@GenerateMocks([ProfileRepository])
void main() {
  provideDummy<BaseResponse<ChangePasswordEntity>>(
    ErrorResponse<ChangePasswordEntity>('Dummy error'),
  );
  late MockProfileRepository mockRepository;
  late ChangePasswordUseCase useCase;

  setUp(() {
    mockRepository = MockProfileRepository();
    useCase = ChangePasswordUseCase(mockRepository);
  });

  group('ChangePasswordUseCase', () {
    const request = ChangePasswordRequestModel(
      currentPassword: 'OldPassword123!',
      newPassword: 'NewPassword123!',
    );

    test(
      'should return SuccessResponse when password changes successfully',
      () async {
        // Arrange
        const entity = ChangePasswordEntity(
          success: true,
          statusCode: 200,
          message: 'Password changed successfully',
        );

        final response = SuccessResponse<ChangePasswordEntity>(entity);

        when(mockRepository.changePassword(request))
            .thenAnswer((_) async => response);

        // Act
        final result = await useCase(request);

        // Assert
        expect(result, isA<SuccessResponse<ChangePasswordEntity>>());

        final successResult = result as SuccessResponse<ChangePasswordEntity>;

        expect(successResult.data, isNotNull);
        expect(successResult.data!.success, true);
        expect(successResult.data!.statusCode, 200);
        expect(successResult.data!.message, 'Password changed successfully');

        verify(mockRepository.changePassword(request)).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    test(
      'should return ErrorResponse when repository returns an error',
      () async {
        // Arrange
        const errorMessage = 'Current password is incorrect';

        final response = ErrorResponse<ChangePasswordEntity>(errorMessage);

        when(mockRepository.changePassword(request))
            .thenAnswer((_) async => response);

        // Act
        final result = await useCase(request);

        // Assert
        expect(result, isA<ErrorResponse<ChangePasswordEntity>>());

        final errorResult = result as ErrorResponse<ChangePasswordEntity>;

        expect(errorResult.errorMessage, errorMessage);

        verify(mockRepository.changePassword(request)).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
