import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/features/profile/data/client/profile_api_client.dart';
import 'package:estehlaky/features/profile/data/data_sources/impl/remote/profile_remote_data_source_impl.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';

import 'profile_remote_data_source_impl_test.mocks.dart';

@GenerateMocks([ProfileApiClient])
void main() {
  late MockProfileApiClient mockApiClient;
  late ProfileRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiClient = MockProfileApiClient();
    dataSource = ProfileRemoteDataSourceImpl(mockApiClient);
  });

  group('ProfileRemoteDataSourceImpl', () {
    group('getProfile', () {
      test('should call getProfile and return response', () async {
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

        when(mockApiClient.getProfile()).thenAnswer((_) async => response);

        // Act
        final result = await dataSource.getProfile();

        // Assert
        expect(result, response);
        expect(result.data.id, 'user-123');
        expect(result.data.email, 'hesham@example.com');

        verify(mockApiClient.getProfile()).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception when getProfile fails', () async {
        // Arrange
        when(mockApiClient.getProfile()).thenThrow(Exception('Network error'));

        // Act & Assert
        expect(() => dataSource.getProfile(), throwsA(isA<Exception>()));

        verify(mockApiClient.getProfile()).called(1);
        verifyNoMoreInteractions(mockApiClient);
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

      test('should call updateProfile with correct request', () async {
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

        when(mockApiClient.updateProfile(request))
            .thenAnswer((_) async => response);

        // Act
        final result = await dataSource.updateProfile(request);

        // Assert
        expect(result, response);
        expect(result.data.fullName, 'Hesham Mohamed');
        expect(result.data.phone, '01012345678');

        verify(mockApiClient.updateProfile(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception when updateProfile fails', () async {
        // Arrange
        when(mockApiClient.updateProfile(request))
            .thenThrow(Exception('Update failed'));

        // Act & Assert
        expect(
          () => dataSource.updateProfile(request),
          throwsA(isA<Exception>()),
        );

        verify(mockApiClient.updateProfile(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });
    });

    group('changePassword', () {
      const request = ChangePasswordRequestModel(
        currentPassword: 'OldPassword123!',
        newPassword: 'NewPassword123!',
      );

      test('should call changePassword with correct request', () async {
        // Arrange
        const response = ChangePasswordResponseModel(
          success: true,
          statusCode: 200,
          message: 'Password changed successfully',
        );

        when(mockApiClient.changePassword(request))
            .thenAnswer((_) async => response);

        // Act
        final result = await dataSource.changePassword(request);

        // Assert
        expect(result, response);
        expect(result.success, true);
        expect(result.statusCode, 200);
        expect(result.message, 'Password changed successfully');

        verify(mockApiClient.changePassword(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception when changePassword fails', () async {
        // Arrange
        when(mockApiClient.changePassword(request))
            .thenThrow(Exception('Password change failed'));

        // Act & Assert
        expect(
          () => dataSource.changePassword(request),
          throwsA(isA<Exception>()),
        );

        verify(mockApiClient.changePassword(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });
    });
  });
}
