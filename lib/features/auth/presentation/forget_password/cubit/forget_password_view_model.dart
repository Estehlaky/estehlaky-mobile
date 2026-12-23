import 'dart:async';

import 'package:estehlaky/config/api_error_handler/api_error_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../../config/base_response/base_response.dart';
import '../../../domain/use_cases/forget_password_usecase.dart';
import '../../../domain/use_cases/reset_password_usecase.dart';
import 'forget_password_state.dart';

@injectable
class ForgetPasswordViewModel extends Cubit<ForgetPasswordState> {
  final ForgetPasswordUseCase _forgetPasswordUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;

  Timer? _timer;

  ForgetPasswordViewModel(
    this._forgetPasswordUseCase,
    this._resetPasswordUseCase,
  ) : super(ForgetPasswordState());

  // Step 1: Check Email
  Future<void> checkEmail(String email) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(
        isLoading: true,
        operation: ForgetPasswordOperation.checkEmail,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await _forgetPasswordUseCase.execute(email: email);

      if (isClosed) return;

      if (result is SuccessResponse) {
        emit(
          state.copyWith(
            isLoading: false,
            step: ForgetPasswordStep.otp,
            operation: ForgetPasswordOperation.checkEmail,
            email: email,
            otp: '',
            remainingSeconds: 30,
            clearErrorMessage: true,
          ),
        );

        startOtpTimer();
      } else if (result is ErrorResponse) {
        emit(
          state.copyWith(isLoading: false, errorMessage: result.errorMessage),
        );
      }
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorCode.general.name,
        ),
      );
    }
  }

  // Step 2: Resend OTP
  Future<void> resendOtp() async {
    if (state.isLoading || state.email == null || !state.canResend) {
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        operation: ForgetPasswordOperation.resendOtp,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await _forgetPasswordUseCase.execute(email: state.email!);

      if (isClosed) return;

      if (result is SuccessResponse) {
        emit(
          state.copyWith(
            isLoading: false,
            remainingSeconds: 30,
            otp: '',
            clearErrorMessage: true,
          ),
        );

        startOtpTimer();
      } else if (result is ErrorResponse) {
        emit(
          state.copyWith(isLoading: false, errorMessage: result.errorMessage),
        );
      }
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorCode.general.name,
        ),
      );
    }
  }

  // Step 3: Store OTP
  // OTP is validated by the reset-password API.
  void onOtpChanged(String otp) {
    emit(state.copyWith(otp: otp, clearErrorMessage: true));
  }

  // Step 4: Reset Password
  Future<void> resetPassword({
    required String password,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return;

    if (state.email == null || state.email!.isEmpty) {
      emit(state.copyWith(errorMessage: ApiErrorCode.validation.name));
      return;
    }

    if (state.otp.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty ||
        password != confirmPassword) {
      emit(state.copyWith(errorMessage: ApiErrorCode.validation.name));
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        operation: ForgetPasswordOperation.resetPassword,
        resetPasswordSuccess: false,
        clearErrorMessage: true,
      ),
    );

    try {
      final result = await _resetPasswordUseCase.execute(
        email: state.email!,
        phone: null,
        otp: state.otp,
        newPassword: password,
      );

      if (isClosed) return;

      if (result is SuccessResponse) {
        _timer?.cancel();

        emit(
          state.copyWith(
            isLoading: false,
            operation: ForgetPasswordOperation.resetPassword,
            resetPasswordSuccess: true,
            clearErrorMessage: true,
          ),
        );
      } else if (result is ErrorResponse) {
        emit(
          state.copyWith(
            isLoading: false,
            operation: ForgetPasswordOperation.resetPassword,
            resetPasswordSuccess: false,
            errorMessage: result.errorMessage,
          ),
        );
      }
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          operation: ForgetPasswordOperation.resetPassword,
          resetPasswordSuccess: false,
          errorMessage: ApiErrorCode.general.name,
        ),
      );
    }
  }

  // OTP Timer
  void startOtpTimer() {
    _timer?.cancel();

    if (isClosed) return;

    emit(state.copyWith(remainingSeconds: 30));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }

      if (state.remainingSeconds <= 1) {
        timer.cancel();

        emit(state.copyWith(remainingSeconds: 0));

        return;
      }

      emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
