import 'package:estehlaky/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/data_sources/contract/remote/profile_remote_data_source.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';

import 'profile_repository_impl_test.mocks.dart';

@GenerateMocks([ProfileRemoteDataSource])
void main() {
  late MockProfileRemoteDataSource mockRemoteDataSource;
  late ProfileRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockProfileRemoteDataSource();
    repository = ProfileRepositoryImpl(mockRemoteDataSource);
  });

  group('ProfileRepositoryImpl', () {
    group('getProfile', () {
      test('should return SuccessResponse when getProfile succeeds', () async {
        // Arrange
        const response = GetProfileResponseModel(
          data: GetProfileDataModel(
            id: 'user-123',
            email: 'hesham@example.com',
            phone: '01012345678',
            fullName: 'Hesham Mohamed',
            preferredLanguage: 'ar',
            theme: 'System',
          ),
          success: true,
          statusCode: 200,
          message: 'Profile retrieved successfully',
        );

        when(mockRemoteDataSource.getProfile())
            .thenAnswer((_) async => response);

        // Act
        final result = await repository.getProfile();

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

        verify(mockRemoteDataSource.getProfile()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });

    group('updateProfile', () {
      const request = UpdateProfileRequestModel(
        fullName: 'Hesham Mohamed',
        phoneNumber: '01012345678',
        profilePictureUrl: 'https://example.com/profile.jpg',
        language: 'ar',
        deviceId: 'device-123',
      );

      test(
        'should return SuccessResponse when updateProfile succeeds',
        () async {
          // Arrange
          const response = UpdateProfileResponseModel(
            data: UpdateProfileDataModel(
              id: 'user-123',
              email: 'hesham@example.com',
              phone: '01012345678',
              fullName: 'Hesham Mohamed',
              preferredLanguage: 'ar',
              theme: 'System',
            ),
            success: true,
            statusCode: 200,
            message: 'Profile updated successfully',
          );

          when(mockRemoteDataSource.updateProfile(request))
              .thenAnswer((_) async => response);

          // Act
          final result = await repository.updateProfile(request);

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

          verify(mockRemoteDataSource.updateProfile(request)).called(1);
          verifyNoMoreInteractions(mockRemoteDataSource);
        },
      );
    });

    group('changePassword', () {
      const request = ChangePasswordRequestModel(
        currentPassword: 'OldPassword123!',
        newPassword: 'NewPassword123!',
      );

      test(
        'should return SuccessResponse when changePassword succeeds',
        () async {
          // Arrange
          const response = ChangePasswordResponseModel(
            success: true,
            statusCode: 200,
            message: 'Password changed successfully',
          );

          when(mockRemoteDataSource.changePassword(request))
              .thenAnswer((_) async => response);

          // Act
          final result = await repository.changePassword(request);

          // Assert
          expect(result, isA<SuccessResponse<ChangePasswordEntity>>());

          final successResult = result as SuccessResponse<ChangePasswordEntity>;

          expect(successResult.data, isNotNull);
          expect(successResult.data!.success, true);
          expect(successResult.data!.statusCode, 200);
          expect(successResult.data!.message, 'Password changed successfully');

          verify(mockRemoteDataSource.changePassword(request)).called(1);
          verifyNoMoreInteractions(mockRemoteDataSource);
        },
      );
    });
  });
}
