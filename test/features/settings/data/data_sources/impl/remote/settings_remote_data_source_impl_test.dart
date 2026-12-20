import 'package:estehlaky/features/settings/data/data_sources/impl/remote/settings_remote_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/features/settings/data/client/settings_api_client.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';

import 'settings_remote_data_source_impl_test.mocks.dart';

@GenerateMocks([SettingsApiClient])
void main() {
  late MockSettingsApiClient mockApiClient;
  late SettingsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockApiClient = MockSettingsApiClient();
    dataSource = SettingsRemoteDataSourceImpl(mockApiClient);
  });

  group('SettingsRemoteDataSourceImpl', () {
    group('requestEmailConfirmation', () {
      final response = RequestEmailConfirmationResponseModel(
        success: true,
        statusCode: 200,
        message: 'Confirmation email sent',
      );

      test('should call apiClient and return response', () async {
        when(mockApiClient.requestEmailConfirmation())
            .thenAnswer((_) async => response);

        final result = await dataSource.requestEmailConfirmation();

        expect(result, response);

        verify(mockApiClient.requestEmailConfirmation()).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception from apiClient', () async {
        when(mockApiClient.requestEmailConfirmation())
            .thenThrow(Exception('Request failed'));

        expect(
          () => dataSource.requestEmailConfirmation(),
          throwsA(isA<Exception>()),
        );

        verify(mockApiClient.requestEmailConfirmation()).called(1);
      });
    });

    group('verifyEmail', () {
      final request = VerifyEmailRequestModel(otp: '123456');

      final response = RequestEmailConfirmationResponseModel(
        success: true,
        statusCode: 200,
        message: 'Email verified successfully',
      );

      test('should call apiClient with correct request', () async {
        when(mockApiClient.verifyEmail(request))
            .thenAnswer((_) async => response);

        final result = await dataSource.verifyEmail(request);

        expect(result, response);

        verify(mockApiClient.verifyEmail(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception from apiClient', () async {
        when(mockApiClient.verifyEmail(request))
            .thenThrow(Exception('Verification failed'));

        expect(
          () => dataSource.verifyEmail(request),
          throwsA(isA<Exception>()),
        );

        verify(mockApiClient.verifyEmail(request)).called(1);
      });
    });

    group('enableTwoFactor', () {
      const response = TwoFactorActionResponseModel(
        success: true,
        statusCode: 200,
        message: 'Two-factor authentication enabled',
      );

      test('should call apiClient and return response', () async {
        when(mockApiClient.enableTwoFactor()).thenAnswer((_) async => response);

        final result = await dataSource.enableTwoFactor();

        expect(result, response);

        verify(mockApiClient.enableTwoFactor()).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception from apiClient', () async {
        when(mockApiClient.enableTwoFactor())
            .thenThrow(Exception('Enable failed'));

        expect(() => dataSource.enableTwoFactor(), throwsA(isA<Exception>()));

        verify(mockApiClient.enableTwoFactor()).called(1);
      });
    });

    group('disableTwoFactor', () {
      final request = TwoFactorDisableRequestModel(password: 'Password123!');

      const response = TwoFactorActionResponseModel(
        success: true,
        statusCode: 200,
        message: 'Two-factor authentication disabled',
      );

      test('should call apiClient with correct request', () async {
        when(mockApiClient.disableTwoFactor(request))
            .thenAnswer((_) async => response);

        final result = await dataSource.disableTwoFactor(request);

        expect(result, response);

        verify(mockApiClient.disableTwoFactor(request)).called(1);
        verifyNoMoreInteractions(mockApiClient);
      });

      test('should propagate exception from apiClient', () async {
        when(mockApiClient.disableTwoFactor(request))
            .thenThrow(Exception('Disable failed'));

        expect(
          () => dataSource.disableTwoFactor(request),
          throwsA(isA<Exception>()),
        );

        verify(mockApiClient.disableTwoFactor(request)).called(1);
      });
    });
  });
}
