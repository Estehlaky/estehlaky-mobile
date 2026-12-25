import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:estehlaky/features/profile/domain/use_cases/get_profile_use_case.dart';

import 'get_profile_use_case_test.mocks.dart';

@GenerateMocks([ProfileRepository])
void main() {
  provideDummy<BaseResponse<GetProfileEntity>>(
    ErrorResponse<GetProfileEntity>('Dummy error'),
  );

  late MockProfileRepository mockRepository;
  late GetProfileUseCase useCase;

  setUp(() {
    mockRepository = MockProfileRepository();
    useCase = GetProfileUseCase(mockRepository);
  });

  group('GetProfileUseCase', () {
    test('should return SuccessResponse when getProfile succeeds', () async {
      // Arrange
      const entity = GetProfileEntity(
        id: 'user-123',
        email: 'hesham@example.com',
        phone: '01012345678',
        fullName: 'Hesham Mohamed',
        preferredLanguage: 'ar',
        theme: 'System',
      );

      final response = SuccessResponse<GetProfileEntity>(entity);

      when(mockRepository.getProfile()).thenAnswer((_) async => response);

      // Act
      final result = await useCase();

      // Assert
      expect(result, isA<SuccessResponse<GetProfileEntity>>());

      final successResult = result as SuccessResponse<GetProfileEntity>;

      expect(successResult.data, isNotNull);
      expect(successResult.data!.id, 'user-123');
      expect(successResult.data!.email, 'hesham@example.com');
      expect(successResult.data!.phone, '01012345678');
      expect(successResult.data!.fullName, 'Hesham Mohamed');
      expect(successResult.data!.preferredLanguage, 'ar');
      expect(successResult.data!.theme, 'System');

      verify(mockRepository.getProfile()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test(
      'should return ErrorResponse when repository returns an error',
      () async {
        // Arrange
        const errorMessage = 'Failed to retrieve profile';

        final response = ErrorResponse<GetProfileEntity>(errorMessage);

        when(mockRepository.getProfile()).thenAnswer((_) async => response);

        // Act
        final result = await useCase();

        // Assert
        expect(result, isA<ErrorResponse<GetProfileEntity>>());

        final errorResult = result as ErrorResponse<GetProfileEntity>;

        expect(errorResult.errorMessage, errorMessage);

        verify(mockRepository.getProfile()).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );
  });
}
