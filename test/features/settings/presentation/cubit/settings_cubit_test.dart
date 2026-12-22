import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/session/session_service.dart';

import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';
import 'package:estehlaky/features/settings/domain/use_cases/logout_use_case.dart';

import 'package:estehlaky/features/settings/domain/use_cases/request_email_confirmation_use_case.dart';
import 'package:estehlaky/features/settings/domain/use_cases/verify_email_use_case.dart';
import 'package:estehlaky/features/settings/domain/use_cases/enable_two_factor_use_case.dart';
import 'package:estehlaky/features/settings/domain/use_cases/disable_two_factor_use_case.dart';

import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'settings_cubit_test.mocks.dart';

@GenerateMocks([
  RequestEmailConfirmationUseCase,
  VerifyEmailUseCase,
  EnableTwoFactorUseCase,
  DisableTwoFactorUseCase,
  SessionService,
  LogoutUseCase,
])
class FakeRequestEmailConfirmation extends Fake
    implements RequestEmailConfirmationEntity {
  @override
  final bool success;

  @override
  final int statusCode;

  @override
  final String message;

  FakeRequestEmailConfirmation({
    this.success = true,
    this.statusCode = 200,
    this.message = 'Success',
  });
}

class FakeTwoFactorAction extends Fake implements TwoFactorActionEntity {
  @override
  final bool success;

  @override
  final int statusCode;

  @override
  final String message;

  FakeTwoFactorAction({
    this.success = true,
    this.statusCode = 200,
    this.message = 'Success',
  });
}

void main() {
  provideDummy<BaseResponse<RequestEmailConfirmationEntity>>(
    ErrorResponse<RequestEmailConfirmationEntity>('Dummy'),
  );

  provideDummy<BaseResponse<TwoFactorActionEntity>>(
    ErrorResponse<TwoFactorActionEntity>('Dummy'),
  );

  late MockRequestEmailConfirmationUseCase mockRequestEmailConfirmation;
  late MockVerifyEmailUseCase mockVerifyEmail;
  late MockEnableTwoFactorUseCase mockEnableTwoFactor;
  late MockDisableTwoFactorUseCase mockDisableTwoFactor;
  late MockSessionService mockSessionService;
  late MockLogoutUseCase mockLogoutUseCase;

  late SettingsCubit cubit;

  setUp(() {
    mockRequestEmailConfirmation = MockRequestEmailConfirmationUseCase();
    mockVerifyEmail = MockVerifyEmailUseCase();
    mockEnableTwoFactor = MockEnableTwoFactorUseCase();
    mockDisableTwoFactor = MockDisableTwoFactorUseCase();
    mockSessionService = MockSessionService();
    mockLogoutUseCase = MockLogoutUseCase();

    cubit = SettingsCubit(
      mockRequestEmailConfirmation,
      mockVerifyEmail,
      mockEnableTwoFactor,
      mockDisableTwoFactor,
      mockSessionService,
      mockLogoutUseCase,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('SettingsCubit', () {
    final emailResponse = FakeRequestEmailConfirmation();
    final twoFactorResponse = FakeTwoFactorAction();

    // ================= EMAIL CONFIRMATION =================

    group('requestEmailConfirmation', () {
      test('emits success when request succeeds', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async =>
              SuccessResponse<RequestEmailConfirmationEntity>(emailResponse),
        );

        await cubit.requestEmailConfirmation();

        expect(cubit.state.requestEmailConfirmation.data, emailResponse);

        verify(mockRequestEmailConfirmation()).called(1);
      });

      test('emits error when response data is null', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async => SuccessResponse<RequestEmailConfirmationEntity>(null),
        );

        await cubit.requestEmailConfirmation();

        expect(
          cubit.state.requestEmailConfirmation.errorMessage,
          'No data received',
        );
      });

      test('emits error when use case returns ErrorResponse', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async =>
              ErrorResponse<RequestEmailConfirmationEntity>('Request failed'),
        );

        await cubit.requestEmailConfirmation();

        expect(
          cubit.state.requestEmailConfirmation.errorMessage,
          'Request failed',
        );
      });

      test('handles already confirmed email from ErrorResponse', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async => ErrorResponse<RequestEmailConfirmationEntity>(
            'Auth.EmailAlreadyConfirmed',
          ),
        );

        await cubit.requestEmailConfirmation();

        expect(cubit.state.emailVerificationStatus.data, true);
      });

      test('handles already confirmed email from exception', () async {
        when(mockRequestEmailConfirmation())
            .thenThrow(Exception('Email already confirmed'));

        await cubit.requestEmailConfirmation();

        expect(cubit.state.emailVerificationStatus.data, true);
      });

      test('emits error when an unexpected exception occurs', () async {
        when(mockRequestEmailConfirmation())
            .thenThrow(Exception('Network error'));

        await cubit.requestEmailConfirmation();

        expect(
          cubit.state.requestEmailConfirmation.errorMessage,
          contains('Network error'),
        );
      });
    });

    // ================= VERIFY EMAIL =================

    group('verifyEmail', () {
      test('emits success when OTP verification succeeds', () async {
        when(mockVerifyEmail(any)).thenAnswer(
          (_) async =>
              SuccessResponse<RequestEmailConfirmationEntity>(emailResponse),
        );

        await cubit.verifyEmail('123456');

        expect(cubit.state.verifyEmail.data, emailResponse);
        expect(cubit.state.emailVerificationStatus.data, true);

        final captured =
            verify(mockVerifyEmail(captureAny)).captured.single
                as VerifyEmailRequestEntity;

        expect(captured.otp, '123456');
      });

      test('emits error when verification response is null', () async {
        when(mockVerifyEmail(any)).thenAnswer(
          (_) async => SuccessResponse<RequestEmailConfirmationEntity>(null),
        );

        await cubit.verifyEmail('123456');

        expect(
          cubit.state.verifyEmail.errorMessage,
          'No verification response received',
        );
      });

      test('emits error when verification response success is false', () async {
        final response = FakeRequestEmailConfirmation(
          success: false,
          message: 'Invalid OTP',
        );

        when(mockVerifyEmail(any)).thenAnswer(
          (_) async =>
              SuccessResponse<RequestEmailConfirmationEntity>(response),
        );

        await cubit.verifyEmail('000000');

        expect(cubit.state.verifyEmail.errorMessage, 'Invalid OTP');
        expect(cubit.state.emailVerificationStatus.data, false);
      });

      test('emits error when verification returns ErrorResponse', () async {
        when(mockVerifyEmail(any)).thenAnswer(
          (_) async =>
              ErrorResponse<RequestEmailConfirmationEntity>('Invalid OTP'),
        );

        await cubit.verifyEmail('000000');

        expect(cubit.state.verifyEmail.errorMessage, 'Invalid OTP');
      });

      test('emits error when verification throws exception', () async {
        when(mockVerifyEmail(any)).thenThrow(Exception('Verification failed'));

        await cubit.verifyEmail('123456');

        expect(
          cubit.state.verifyEmail.errorMessage,
          contains('Verification failed'),
        );
      });
    });

    // ================= CHECK EMAIL STATUS =================

    group('checkEmailVerificationStatus', () {
      test('sets email status to false when request succeeds', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async =>
              SuccessResponse<RequestEmailConfirmationEntity>(emailResponse),
        );

        await cubit.checkEmailVerificationStatus();

        expect(cubit.state.emailVerificationStatus.data, false);
      });

      test('sets email status to true when already confirmed', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async => ErrorResponse<RequestEmailConfirmationEntity>(
            'Email already confirmed',
          ),
        );

        await cubit.checkEmailVerificationStatus();

        expect(cubit.state.emailVerificationStatus.data, true);
      });

      test('sets email status to false for other API errors', () async {
        when(mockRequestEmailConfirmation()).thenAnswer(
          (_) async =>
              ErrorResponse<RequestEmailConfirmationEntity>('Network error'),
        );

        await cubit.checkEmailVerificationStatus();

        expect(cubit.state.emailVerificationStatus.data, false);
      });

      test(
        'sets email status to true for already confirmed exception',
        () async {
          when(mockRequestEmailConfirmation())
              .thenThrow(Exception('Email already confirmed'));

          await cubit.checkEmailVerificationStatus();

          expect(cubit.state.emailVerificationStatus.data, true);
        },
      );

      test('sets error for unexpected exception', () async {
        when(mockRequestEmailConfirmation())
            .thenThrow(Exception('Unexpected error'));

        await cubit.checkEmailVerificationStatus();

        expect(
          cubit.state.emailVerificationStatus.errorMessage,
          contains('Unexpected error'),
        );
      });
    });

    // ================= LOAD TWO FACTOR STATUS =================

    group('loadTwoFactorStatus', () {
      test('loads enabled status from SessionService', () async {
        when(mockSessionService.getTwoFactorStatus())
            .thenAnswer((_) async => true);

        await cubit.loadTwoFactorStatus();

        expect(cubit.state.twoFactorStatus.data, true);

        verify(mockSessionService.getTwoFactorStatus()).called(1);
      });

      test('loads disabled status from SessionService', () async {
        when(mockSessionService.getTwoFactorStatus())
            .thenAnswer((_) async => false);

        await cubit.loadTwoFactorStatus();

        expect(cubit.state.twoFactorStatus.data, false);
      });

      test('returns false when SessionService throws exception', () async {
        when(mockSessionService.getTwoFactorStatus())
            .thenThrow(Exception('Storage error'));

        await cubit.loadTwoFactorStatus();

        expect(cubit.state.twoFactorStatus.data, false);
      });
    });

    // ================= ENABLE TWO FACTOR =================

    group('enableTwoFactor', () {
      test('enables 2FA and saves status when request succeeds', () async {
        when(mockEnableTwoFactor()).thenAnswer(
          (_) async =>
              SuccessResponse<TwoFactorActionEntity>(twoFactorResponse),
        );

        when(mockSessionService.saveTwoFactorStatus(true))
            .thenAnswer((_) async {});

        await cubit.enableTwoFactor();

        expect(cubit.state.enableTwoFactor.data, twoFactorResponse);
        expect(cubit.state.twoFactorStatus.data, true);

        verify(mockEnableTwoFactor()).called(1);
        verify(mockSessionService.saveTwoFactorStatus(true)).called(1);
      });

      test('emits error when response data is null', () async {
        when(
          mockEnableTwoFactor(),
        ).thenAnswer((_) async => SuccessResponse<TwoFactorActionEntity>(null));

        await cubit.enableTwoFactor();

        expect(
          cubit.state.enableTwoFactor.errorMessage,
          'Unable to enable two-factor authentication',
        );
      });

      test('emits error when response success is false', () async {
        final response = FakeTwoFactorAction(
          success: false,
          message: 'Unable to enable 2FA',
        );

        when(mockEnableTwoFactor()).thenAnswer(
          (_) async => SuccessResponse<TwoFactorActionEntity>(response),
        );

        await cubit.enableTwoFactor();

        expect(
          cubit.state.enableTwoFactor.errorMessage,
          'Unable to enable 2FA',
        );
      });

      test('handles already enabled API error', () async {
        when(mockEnableTwoFactor()).thenAnswer(
          (_) async => ErrorResponse<TwoFactorActionEntity>(
            'Auth.TwoFactorAlreadyEnabled',
          ),
        );

        when(mockSessionService.saveTwoFactorStatus(true))
            .thenAnswer((_) async {});

        await cubit.enableTwoFactor();

        expect(cubit.state.twoFactorStatus.data, true);

        verify(mockSessionService.saveTwoFactorStatus(true)).called(1);
      });

      test('handles already enabled exception', () async {
        when(mockEnableTwoFactor())
            .thenThrow(Exception('Two-factor authentication already enabled'));

        when(mockSessionService.saveTwoFactorStatus(true))
            .thenAnswer((_) async {});

        await cubit.enableTwoFactor();

        expect(cubit.state.twoFactorStatus.data, true);
      });

      test('emits error for other API errors', () async {
        when(mockEnableTwoFactor()).thenAnswer(
          (_) async => ErrorResponse<TwoFactorActionEntity>('Server error'),
        );

        await cubit.enableTwoFactor();

        expect(cubit.state.enableTwoFactor.errorMessage, 'Server error');
      });

      test('does not fail when saving enabled status throws', () async {
        when(mockEnableTwoFactor()).thenAnswer(
          (_) async =>
              SuccessResponse<TwoFactorActionEntity>(twoFactorResponse),
        );

        when(mockSessionService.saveTwoFactorStatus(true))
            .thenThrow(Exception('Storage error'));

        await cubit.enableTwoFactor();

        expect(cubit.state.enableTwoFactor.data, twoFactorResponse);
        expect(cubit.state.twoFactorStatus.data, true);
      });
    });

    // ================= DISABLE TWO FACTOR =================

    group('disableTwoFactor', () {
      test('disables 2FA and saves status when request succeeds', () async {
        when(mockDisableTwoFactor(any)).thenAnswer(
          (_) async =>
              SuccessResponse<TwoFactorActionEntity>(twoFactorResponse),
        );

        when(mockSessionService.saveTwoFactorStatus(false))
            .thenAnswer((_) async {});

        await cubit.disableTwoFactor('Password123');

        expect(cubit.state.disableTwoFactor.data, twoFactorResponse);
        expect(cubit.state.twoFactorStatus.data, false);

        final captured =
            verify(mockDisableTwoFactor(captureAny)).captured.single
                as TwoFactorDisableRequestEntity;

        expect(captured.password, 'Password123');

        verify(mockSessionService.saveTwoFactorStatus(false)).called(1);
      });

      test('emits error when response data is null', () async {
        when(
          mockDisableTwoFactor(any),
        ).thenAnswer((_) async => SuccessResponse<TwoFactorActionEntity>(null));

        await cubit.disableTwoFactor('Password123');

        expect(
          cubit.state.disableTwoFactor.errorMessage,
          'Unable to disable two-factor authentication',
        );
      });

      test('emits error when response success is false', () async {
        final response = FakeTwoFactorAction(
          success: false,
          message: 'Incorrect password',
        );

        when(mockDisableTwoFactor(any)).thenAnswer(
          (_) async => SuccessResponse<TwoFactorActionEntity>(response),
        );

        await cubit.disableTwoFactor('wrong-password');

        expect(cubit.state.disableTwoFactor.errorMessage, 'Incorrect password');
      });

      test('emits error when API returns ErrorResponse', () async {
        when(mockDisableTwoFactor(any)).thenAnswer(
          (_) async =>
              ErrorResponse<TwoFactorActionEntity>('Incorrect password'),
        );

        await cubit.disableTwoFactor('wrong-password');

        expect(cubit.state.disableTwoFactor.errorMessage, 'Incorrect password');
      });

      test('emits error when use case throws exception', () async {
        when(mockDisableTwoFactor(any)).thenThrow(Exception('Network error'));

        await cubit.disableTwoFactor('Password123');

        expect(
          cubit.state.disableTwoFactor.errorMessage,
          contains('Network error'),
        );
      });

      test('does not fail when saving disabled status throws', () async {
        when(mockDisableTwoFactor(any)).thenAnswer(
          (_) async =>
              SuccessResponse<TwoFactorActionEntity>(twoFactorResponse),
        );

        when(mockSessionService.saveTwoFactorStatus(false))
            .thenThrow(Exception('Storage error'));

        await cubit.disableTwoFactor('Password123');

        expect(cubit.state.disableTwoFactor.data, twoFactorResponse);
        expect(cubit.state.twoFactorStatus.data, false);
      });
    });

    // ================= RESET TWO FACTOR STATE =================

    group('resetTwoFactorState', () {
      test('resets enable and disable states', () async {
        when(mockEnableTwoFactor()).thenAnswer(
          (_) async =>
              SuccessResponse<TwoFactorActionEntity>(twoFactorResponse),
        );

        when(mockSessionService.saveTwoFactorStatus(true))
            .thenAnswer((_) async {});

        await cubit.enableTwoFactor();

        cubit.resetTwoFactorState();

        expect(cubit.state.enableTwoFactor.data, isNull);
        expect(cubit.state.disableTwoFactor.data, isNull);
      });
    });
  });
}
