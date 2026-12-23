import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/use_cases/forget_password_usecase.dart';
import 'package:estehlaky/features/auth/domain/use_cases/reset_password_usecase.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_state.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockForgetPasswordUseCase extends Mock implements ForgetPasswordUseCase {}

class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}

void main() {
  late MockForgetPasswordUseCase mockForgetPasswordUseCase;
  late MockResetPasswordUseCase mockResetPasswordUseCase;
  late ForgetPasswordViewModel viewModel;
  var viewModelClosed = false;

  setUp(() {
    mockForgetPasswordUseCase = MockForgetPasswordUseCase();
    mockResetPasswordUseCase = MockResetPasswordUseCase();
    viewModelClosed = false;
    viewModel = ForgetPasswordViewModel(
      mockForgetPasswordUseCase,
      mockResetPasswordUseCase,
    );
  });

  tearDown(() async {
    if (!viewModelClosed) {
      await viewModel.close();
    }
  });

  Future<void> prepareForReset() async {
    when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
        .thenAnswer((_) async => SuccessResponse<void>(null));

    await viewModel.checkEmail('user@example.com');
    viewModel.onOtpChanged('123456');
  }

  group('ForgetPasswordViewModel', () {
    test('starts in the email step', () {
      expect(viewModel.state.step, ForgetPasswordStep.email);
      expect(viewModel.state.operation, ForgetPasswordOperation.none);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.errorMessage, isNull);
    });

    test('stores the email and advances to OTP after check succeeds', () async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => SuccessResponse<void>(null));

      await viewModel.checkEmail('user@example.com');

      expect(viewModel.state.step, ForgetPasswordStep.otp);
      expect(viewModel.state.operation, ForgetPasswordOperation.checkEmail);
      expect(viewModel.state.email, 'user@example.com');
      expect(viewModel.state.otp, isEmpty);
      expect(viewModel.state.remainingSeconds, 30);
      expect(viewModel.state.isLoading, isFalse);
      verify(() => mockForgetPasswordUseCase.execute(email: 'user@example.com'))
          .called(1);
    });

    test('stores the error when checking the email fails', () async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => ErrorResponse<void>('Email was not found'));

      await viewModel.checkEmail('unknown@example.com');

      expect(viewModel.state.step, ForgetPasswordStep.email);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.errorMessage, 'Email was not found');
      expect(viewModel.state.email, isNull);
    });

    test('OTP updates clear an existing error', () async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => ErrorResponse<void>('Email was not found'));

      await viewModel.checkEmail('unknown@example.com');
      viewModel.onOtpChanged('123456');

      expect(viewModel.state.otp, '123456');
      expect(viewModel.state.errorMessage, isNull);
    });

    test(
      'does not resend before an email is ready and the timer expires',
      () async {
        await viewModel.resendOtp();

        expect(viewModel.state.isLoading, isFalse);
        verifyNever(
          () => mockForgetPasswordUseCase.execute(email: any(named: 'email')),
        );
      },
    );

    testWidgets('counts down the resend timer and resends after it expires', (
      tester,
    ) async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => SuccessResponse<void>(null));

      await viewModel.checkEmail('user@example.com');

      await tester.pump(const Duration(seconds: 1));
      expect(viewModel.state.remainingSeconds, 29);

      await tester.pump(const Duration(seconds: 29));
      expect(viewModel.state.remainingSeconds, 0);
      expect(viewModel.state.canResend, isTrue);

      await viewModel.resendOtp();
      expect(viewModel.state.operation, ForgetPasswordOperation.resendOtp);
      expect(viewModel.state.remainingSeconds, 30);
      expect(viewModel.state.otp, isEmpty);
      expect(viewModel.state.isLoading, isFalse);
      verify(() => mockForgetPasswordUseCase.execute(email: 'user@example.com'))
          .called(2);

      await viewModel.close();
      viewModelClosed = true;
    });

    test('reports missing email without calling reset use case', () async {
      await viewModel.resetPassword(
        password: 'new-password',
        confirmPassword: 'new-password',
      );

      expect(viewModel.state.errorMessage, ApiErrorCode.validation.name);

      verifyNever(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });

    test('reports missing OTP before attempting password reset', () async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => SuccessResponse<void>(null));

      await viewModel.checkEmail('user@example.com');

      await viewModel.resetPassword(
        password: 'new-password',
        confirmPassword: 'new-password',
      );

      expect(viewModel.state.errorMessage, ApiErrorCode.validation.name);

      verifyNever(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });

    test(
      'reports mismatched passwords before calling reset use case',
      () async {
        await prepareForReset();

        await viewModel.resetPassword(
          password: 'new-password',
          confirmPassword: 'different-password',
        );

        expect(viewModel.state.errorMessage, ApiErrorCode.validation.name);

        verifyNever(
          () => mockResetPasswordUseCase.execute(
            email: any(named: 'email'),
            phone: any(named: 'phone'),
            otp: any(named: 'otp'),
            newPassword: any(named: 'newPassword'),
          ),
        );
      },
    );

    test('resets the password and marks the operation successful', () async {
      await prepareForReset();
      when(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async => SuccessResponse<void>(null));

      await viewModel.resetPassword(
        password: 'new-password',
        confirmPassword: 'new-password',
      );

      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.operation, ForgetPasswordOperation.resetPassword);
      expect(viewModel.state.resetPasswordSuccess, isTrue);
      expect(viewModel.state.errorMessage, isNull);
      verify(
        () => mockResetPasswordUseCase.execute(
          email: 'user@example.com',
          phone: null,
          otp: '123456',
          newPassword: 'new-password',
        ),
      ).called(1);
    });

    test('stores the reset API error', () async {
      await prepareForReset();
      when(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async => ErrorResponse<void>('Invalid OTP'));

      await viewModel.resetPassword(
        password: 'new-password',
        confirmPassword: 'new-password',
      );

      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.resetPasswordSuccess, isFalse);
      expect(viewModel.state.errorMessage, 'Invalid OTP');
    });
  });
}
