import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:estehlaky/features/profile/domain/use_cases/update_profile_use_case.dart';

import 'update_profile_use_case_test.mocks.dart';

@GenerateMocks([ProfileRepository])
void main() {
  provideDummy<BaseResponse<UpdateProfileEntity>>(
    ErrorResponse<UpdateProfileEntity>('Dummy error'),
  );

  late MockProfileRepository mockRepository;
  late UpdateProfileUseCase useCase;

  setUp(() {
    mockRepository = MockProfileRepository();
    useCase = UpdateProfileUseCase(mockRepository);
  });

  group('UpdateProfileUseCase', () {
    const request = UpdateProfileRequestModel(
      fullName: 'Hesham Mohamed',
      phoneNumber: '01012345678',
      profilePictureUrl: 'https://example.com/profile.jpg',
      language: 'ar',
      deviceId: 'device-123',
    );

    test('should return SuccessResponse when updateProfile succeeds', () async {
      // Arrange
      const entity = UpdateProfileEntity(
        id: 'user-123',
        email: 'hesham@example.com',
        phone: '01012345678',
        fullName: 'Hesham Mohamed',
        preferredLanguage: 'ar',
        theme: 'System',
      );

      final response = SuccessResponse<UpdateProfileEntity>(entity);

      when(mockRepository.updateProfile(request))
          .thenAnswer((_) async => response);

      // Act
      final result = await useCase(request);

      // Assert
      expect(result, isA<SuccessResponse<UpdateProfileEntity>>());

      final successResult = result as SuccessResponse<UpdateProfileEntity>;

      expect(successResult.data, isNotNull);
      expect(successResult.data!.id, 'user-123');
      expect(successResult.data!.email, 'hesham@example.com');
      expect(successResult.data!.phone, '01012345678');
      expect(successResult.data!.fullName, 'Hesham Mohamed');
      expect(successResult.data!.preferredLanguage, 'ar');
      expect(successResult.data!.theme, 'System');

      verify(mockRepository.updateProfile(request)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test(
      'should return ErrorResponse when repository returns an error',
      () async {
        // Arrange
        const errorMessage = 'Failed to update profile';

        final response = ErrorResponse<UpdateProfileEntity>(errorMessage);

        when(mockRepository.updateProfile(request))
            .thenAnswer((_) async => response);

        // Act
        final result = await useCase(request);

        // Assert
        expect(result, isA<ErrorResponse<UpdateProfileEntity>>());

        final errorResult = result as ErrorResponse<UpdateProfileEntity>;

        expect(errorResult.errorMessage, errorMessage);

        verify(mockRepository.updateProfile(request)).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
