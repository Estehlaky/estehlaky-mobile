import 'package:estehlaky/features/settings/data/repositories/settings_repositories_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/data/data_sources/contract/remote/settings_remote_data_source.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';

import 'settings_repositories_impl_test.mocks.dart';

@GenerateMocks([SettingsRemoteDataSource])
void main() {
  late MockSettingsRemoteDataSource mockRemoteDataSource;
  late SettingsRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockSettingsRemoteDataSource();
    repository = SettingsRepositoryImpl(mockRemoteDataSource);
  });

  group('SettingsRepositoryImpl', () {
    group('requestEmailConfirmation', () {
      test('should return SuccessResponse when request succeeds', () async {
        final response = RequestEmailConfirmationResponseModel(
          success: true,
          statusCode: 200,
          message: 'Confirmation email sent',
        );

        when(mockRemoteDataSource.requestEmailConfirmation())
            .thenAnswer((_) async => response);

        final result = await repository.requestEmailConfirmation();

        expect(result, isA<SuccessResponse<RequestEmailConfirmationEntity>>());

        verify(mockRemoteDataSource.requestEmailConfirmation()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.requestEmailConfirmation())
            .thenThrow(Exception('Request failed'));

        final result = await repository.requestEmailConfirmation();

        expect(result, isA<ErrorResponse<RequestEmailConfirmationEntity>>());

        verify(mockRemoteDataSource.requestEmailConfirmation()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });

    group('verifyEmail', () {
      final request = VerifyEmailRequestEntity(otp: '123456');

      test('should map request entity and return SuccessResponse', () async {
        final response = RequestEmailConfirmationResponseModel(
          success: true,
          statusCode: 200,
          message: 'Email verified successfully',
        );

        when(mockRemoteDataSource.verifyEmail(any))
            .thenAnswer((_) async => response);

        final result = await repository.verifyEmail(request);

        expect(result, isA<SuccessResponse<RequestEmailConfirmationEntity>>());

        final capturedRequest =
            verify(mockRemoteDataSource.verifyEmail(captureAny)).captured.single
                as VerifyEmailRequestModel;

        expect(capturedRequest.otp, request.otp);

        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.verifyEmail(any))
            .thenThrow(Exception('Verification failed'));

        final result = await repository.verifyEmail(request);

        expect(result, isA<ErrorResponse<RequestEmailConfirmationEntity>>());

        verify(mockRemoteDataSource.verifyEmail(any)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });

    group('enableTwoFactor', () {
      test('should return SuccessResponse when enabling succeeds', () async {
        const response = TwoFactorActionResponseModel(
          success: true,
          statusCode: 200,
          message: 'Two-factor authentication enabled',
        );

        when(mockRemoteDataSource.enableTwoFactor())
            .thenAnswer((_) async => response);

        final result = await repository.enableTwoFactor();

        expect(result, isA<SuccessResponse<TwoFactorActionEntity>>());

        verify(mockRemoteDataSource.enableTwoFactor()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should return ErrorResponse when enabling fails', () async {
        const response = TwoFactorActionResponseModel(
          success: false,
          statusCode: 400,
          message: 'Failed to enable two-factor authentication',
        );

        when(mockRemoteDataSource.enableTwoFactor())
            .thenAnswer((_) async => response);

        final result = await repository.enableTwoFactor();

        expect(result, isA<ErrorResponse<TwoFactorActionEntity>>());

        verify(mockRemoteDataSource.enableTwoFactor()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.enableTwoFactor())
            .thenThrow(Exception('Enable failed'));

        final result = await repository.enableTwoFactor();

        expect(result, isA<ErrorResponse<TwoFactorActionEntity>>());

        verify(mockRemoteDataSource.enableTwoFactor()).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });

    group('disableTwoFactor', () {
      final request = TwoFactorDisableRequestEntity(password: 'Password123!');

      test('should map request entity and return SuccessResponse', () async {
        const response = TwoFactorActionResponseModel(
          success: true,
          statusCode: 200,
          message: 'Two-factor authentication disabled',
        );

        when(mockRemoteDataSource.disableTwoFactor(any))
            .thenAnswer((_) async => response);

        final result = await repository.disableTwoFactor(request);

        expect(result, isA<SuccessResponse<TwoFactorActionEntity>>());

        final capturedRequest =
            verify(mockRemoteDataSource.disableTwoFactor(captureAny))
                    .captured
                    .single
                as TwoFactorDisableRequestModel;

        expect(capturedRequest.password, request.password);

        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should return ErrorResponse when disabling fails', () async {
        const response = TwoFactorActionResponseModel(
          success: false,
          statusCode: 400,
          message: 'Failed to disable two-factor authentication',
        );

        when(mockRemoteDataSource.disableTwoFactor(any))
            .thenAnswer((_) async => response);

        final result = await repository.disableTwoFactor(request);

        expect(result, isA<ErrorResponse<TwoFactorActionEntity>>());

        verify(mockRemoteDataSource.disableTwoFactor(any)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });

      test('should handle exception from remote data source', () async {
        when(mockRemoteDataSource.disableTwoFactor(any))
            .thenThrow(Exception('Disable failed'));

        final result = await repository.disableTwoFactor(request);

        expect(result, isA<ErrorResponse<TwoFactorActionEntity>>());

        verify(mockRemoteDataSource.disableTwoFactor(any)).called(1);
        verifyNoMoreInteractions(mockRemoteDataSource);
      });
    });
  });
}
