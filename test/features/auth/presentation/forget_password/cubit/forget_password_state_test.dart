import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ForgetPasswordState', () {
    test('creates an initial state', () {
      final state = ForgetPasswordState();

      expect(state.step, ForgetPasswordStep.email);
      expect(state.operation, ForgetPasswordOperation.none);
      expect(state.otp, isEmpty);
      expect(state.otpToken, isEmpty);
      expect(state.email, isNull);
      expect(state.remainingSeconds, 30);
      expect(state.resetPasswordSuccess, isFalse);
      expect(state.canResend, isFalse);
    });

    test('allows resend only when the timer is finished and not loading', () {
      expect(ForgetPasswordState(remainingSeconds: 0).canResend, isTrue);
      expect(
        ForgetPasswordState(remainingSeconds: 0, isLoading: true).canResend,
        isFalse,
      );
      expect(
        ForgetPasswordState(
          remainingSeconds: 0,
          operation: ForgetPasswordOperation.resendOtp,
        ).canResend,
        isFalse,
      );
    });

    test('copyWith updates state and supports clearing nullable fields', () {
      final state = ForgetPasswordState(
        email: 'user@example.com',
        otp: '123456',
        errorMessage: 'Previous error',
        resetPasswordSuccess: true,
      );

      final updatedState = state.copyWith(
        step: ForgetPasswordStep.resetPassword,
        operation: ForgetPasswordOperation.resetPassword,
        otp: '',
        remainingSeconds: 0,
        resetPasswordSuccess: false,
        isLoading: true,
        clearErrorMessage: true,
        clearEmail: true,
      );

      expect(updatedState.step, ForgetPasswordStep.resetPassword);
      expect(updatedState.operation, ForgetPasswordOperation.resetPassword);
      expect(updatedState.otp, isEmpty);
      expect(updatedState.email, isNull);
      expect(updatedState.remainingSeconds, 0);
      expect(updatedState.resetPasswordSuccess, isFalse);
      expect(updatedState.isLoading, isTrue);
      expect(updatedState.errorMessage, isNull);
    });

    test('compares state values with Equatable', () {
      final firstState = ForgetPasswordState(
        step: ForgetPasswordStep.otp,
        email: 'user@example.com',
        otp: '123456',
      );
      final equalState = ForgetPasswordState(
        step: ForgetPasswordStep.otp,
        email: 'user@example.com',
        otp: '123456',
      );

      expect(firstState, equals(equalState));
      expect(firstState.copyWith(otp: '654321'), isNot(equals(firstState)));
      expect(firstState.props, contains(ForgetPasswordStep.otp));
    });
  });
}
