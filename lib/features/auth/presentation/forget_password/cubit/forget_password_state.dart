import 'package:equatable/equatable.dart';

import '../../../../../config/base_state/base_state.dart';

enum ForgetPasswordStep { email, otp, resetPassword }

enum ForgetPasswordOperation {
  none,
  checkEmail,
  resendOtp,
  verifyOtp,
  resetPassword,
}

class ForgetPasswordState extends BaseState<dynamic> with Equatable {
  final ForgetPasswordStep step;
  final ForgetPasswordOperation operation;

  final String otp;
  final String otpToken;
  final String? email;

  final int remainingSeconds;
  final bool resetPasswordSuccess;

  ForgetPasswordState({
    this.step = ForgetPasswordStep.email,
    this.operation = ForgetPasswordOperation.none,
    this.otp = '',
    this.otpToken = '',
    this.email,
    this.remainingSeconds = 30,
    this.resetPasswordSuccess = false,
    super.isLoading = false,
    super.errorMessage,
    super.data,
  });

  bool get canResend =>
      remainingSeconds == 0 &&
      !isLoading &&
      operation != ForgetPasswordOperation.resendOtp;

  @override
  ForgetPasswordState copyWith({
    ForgetPasswordStep? step,
    ForgetPasswordOperation? operation,
    String? otp,
    String? otpToken,
    String? email,
    int? remainingSeconds,
    bool? resetPasswordSuccess,
    bool? isLoading,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool clearEmail = false,
    dynamic data,
  }) {
    return ForgetPasswordState(
      step: step ?? this.step,
      operation: operation ?? this.operation,
      otp: otp ?? this.otp,
      otpToken: otpToken ?? this.otpToken,
      email: clearEmail ? null : email ?? this.email,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      resetPasswordSuccess: resetPasswordSuccess ?? this.resetPasswordSuccess,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [
    step,
    operation,
    otp,
    otpToken,
    email,
    remainingSeconds,
    resetPasswordSuccess,
    isLoading,
    errorMessage,
    data,
  ];
}
