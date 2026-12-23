import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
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

import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  final RequestEmailConfirmationUseCase _requestEmailConfirmationUseCase;
  final VerifyEmailUseCase _verifyEmailUseCase;
  final EnableTwoFactorUseCase _enableTwoFactorUseCase;
  final DisableTwoFactorUseCase _disableTwoFactorUseCase;
  final SessionService _sessionService;
  final LogoutUseCase _logoutUseCase;

  SettingsCubit(
    this._requestEmailConfirmationUseCase,
    this._verifyEmailUseCase,
    this._enableTwoFactorUseCase,
    this._disableTwoFactorUseCase,
    this._sessionService,
    this._logoutUseCase,
  ) : super(SettingsState.initial());

  // ==================== EMAIL CONFIRMATION ====================

  Future<void> requestEmailConfirmation() async {
    if (state.requestEmailConfirmation.isLoading) return;

    emit(state.copyWith(requestEmailConfirmation: BaseState.loading()));

    try {
      final result = await _requestEmailConfirmationUseCase();

      if (isClosed) return;

      switch (result) {
        case SuccessResponse<RequestEmailConfirmationEntity>():
          final data = result.data;

          emit(
            state.copyWith(
              requestEmailConfirmation: data != null
                  ? BaseState.success(data)
                  : BaseState.error('general'),
            ),
          );

        case ErrorResponse<RequestEmailConfirmationEntity>():
          final errorMessage = result.errorMessage;

          if (_isEmailAlreadyConfirmed(errorMessage)) {
            emit(
              state.copyWith(
                requestEmailConfirmation:
                    BaseState<RequestEmailConfirmationEntity>.initial(),
                emailVerificationStatus: BaseState<bool>.success(true),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              requestEmailConfirmation: BaseState.error(errorMessage),
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('Request email confirmation failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      final errorMessage = e.toString();

      if (_isEmailAlreadyConfirmed(errorMessage)) {
        emit(
          state.copyWith(
            requestEmailConfirmation:
                BaseState<RequestEmailConfirmationEntity>.initial(),
            emailVerificationStatus: BaseState<bool>.success(true),
          ),
        );
        return;
      }

      emit(
        state.copyWith(requestEmailConfirmation: BaseState.error(errorMessage)),
      );
    }
  }

  Future<void> verifyEmail(String otp) async {
    if (state.verifyEmail.isLoading) return;

    emit(state.copyWith(verifyEmail: BaseState.loading()));

    try {
      final result = await _verifyEmailUseCase(
        VerifyEmailRequestEntity(otp: otp),
      );

      if (isClosed) return;

      switch (result) {
        case SuccessResponse<RequestEmailConfirmationEntity>():
          final data = result.data;

          if (data == null) {
            emit(state.copyWith(verifyEmail: BaseState.error('general')));
            return;
          }

          if (data.success) {
            emit(
              state.copyWith(
                verifyEmail: BaseState.success(data),
                emailVerificationStatus: BaseState<bool>.success(true),
              ),
            );
          } else {
            emit(
              state.copyWith(
                verifyEmail: BaseState.error(data.message),
                emailVerificationStatus: BaseState<bool>.success(false),
              ),
            );
          }

        case ErrorResponse<RequestEmailConfirmationEntity>():
          emit(
            state.copyWith(verifyEmail: BaseState.error(result.errorMessage)),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('Verify email failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(state.copyWith(verifyEmail: BaseState.error(e.toString())));
    }
  }

  bool _isEmailAlreadyConfirmed(String message) {
    final normalizedMessage = message.toLowerCase();

    return normalizedMessage.contains('auth.emailalreadyconfirmed') ||
        normalizedMessage.contains('already confirmed');
  }

  // This method must NOT call requestEmailConfirmationUseCase.
  // That use case sends an email; it does not retrieve verification status.
  //
  // A real status check requires a read-only backend endpoint
  // or a verified status property from the user's profile.
  Future<void> checkEmailVerificationStatus() async {
    if (state.emailVerificationStatus.isLoading) return;

    // Preserve the current status instead of sending another email request.
    if (state.emailVerificationStatus.data != null) return;

    emit(state.copyWith(emailVerificationStatus: BaseState<bool>.initial()));
  }

  // ==================== TWO FACTOR AUTHENTICATION ====================

  Future<void> loadTwoFactorStatus() async {
    if (state.twoFactorStatus.isLoading) return;

    emit(state.copyWith(twoFactorStatus: BaseState<bool>.loading()));

    try {
      final isEnabled = await _sessionService.getTwoFactorStatus();

      if (isClosed) return;

      emit(state.copyWith(twoFactorStatus: BaseState<bool>.success(isEnabled)));
    } catch (e, stackTrace) {
      debugPrint('Failed to load 2FA status: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(state.copyWith(twoFactorStatus: BaseState<bool>.success(false)));
    }
  }

  Future<void> _saveTwoFactorStatus(bool isEnabled) async {
    try {
      await _sessionService.saveTwoFactorStatus(isEnabled);
    } catch (e) {
      debugPrint('Failed to save 2FA status: $e');
    }
  }

  Future<void> enableTwoFactor() async {
    if (state.enableTwoFactor.isLoading) return;

    emit(
      state.copyWith(
        enableTwoFactor: BaseState<TwoFactorActionEntity>.loading(),
      ),
    );

    try {
      final result = await _enableTwoFactorUseCase();

      if (isClosed) return;

      switch (result) {
        case SuccessResponse<TwoFactorActionEntity>():
          final data = result.data;

          if (data == null || !data.success) {
            emit(
              state.copyWith(
                enableTwoFactor: BaseState<TwoFactorActionEntity>.error(
                  data?.message ?? 'Unable to enable two-factor authentication',
                ),
              ),
            );
            return;
          }

          await _saveTwoFactorStatus(true);

          if (isClosed) return;

          emit(
            state.copyWith(
              enableTwoFactor: BaseState<TwoFactorActionEntity>.success(data),
              twoFactorStatus: BaseState<bool>.success(true),
            ),
          );

        case ErrorResponse<TwoFactorActionEntity>():
          final errorMessage = result.errorMessage;
          final normalizedMessage = errorMessage.toLowerCase();

          if (normalizedMessage.contains('auth.twofactoralreadyenabled') ||
              normalizedMessage.contains('already enabled')) {
            await _saveTwoFactorStatus(true);

            if (isClosed) return;

            emit(
              state.copyWith(
                enableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
                twoFactorStatus: BaseState<bool>.success(true),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              enableTwoFactor: BaseState<TwoFactorActionEntity>.error(
                errorMessage,
              ),
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('Enable 2FA failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      final errorMessage = e.toString().toLowerCase();

      if (errorMessage.contains('auth.twofactoralreadyenabled') ||
          errorMessage.contains('already enabled')) {
        await _saveTwoFactorStatus(true);

        if (isClosed) return;

        emit(
          state.copyWith(
            enableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
            twoFactorStatus: BaseState<bool>.success(true),
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          enableTwoFactor: BaseState<TwoFactorActionEntity>.error(e.toString()),
        ),
      );
    }
  }

  Future<void> disableTwoFactor(String password) async {
    if (state.disableTwoFactor.isLoading) return;

    emit(
      state.copyWith(
        disableTwoFactor: BaseState<TwoFactorActionEntity>.loading(),
      ),
    );

    try {
      final result = await _disableTwoFactorUseCase(
        TwoFactorDisableRequestEntity(password: password),
      );

      if (isClosed) return;

      switch (result) {
        case SuccessResponse<TwoFactorActionEntity>():
          final data = result.data;

          if (data == null || !data.success) {
            emit(
              state.copyWith(
                disableTwoFactor: BaseState<TwoFactorActionEntity>.error(
                  data?.message ??
                      'Unable to disable two-factor authentication',
                ),
              ),
            );
            return;
          }

          await _saveTwoFactorStatus(false);

          if (isClosed) return;

          emit(
            state.copyWith(
              disableTwoFactor: BaseState<TwoFactorActionEntity>.success(data),
              twoFactorStatus: BaseState<bool>.success(false),
            ),
          );

        case ErrorResponse<TwoFactorActionEntity>():
          emit(
            state.copyWith(
              disableTwoFactor: BaseState<TwoFactorActionEntity>.error(
                result.errorMessage,
              ),
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('Disable 2FA failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        state.copyWith(
          disableTwoFactor: BaseState<TwoFactorActionEntity>.error(
            e.toString(),
          ),
        ),
      );
    }
  }

  // ==================== RESET TWO FACTOR STATES ====================

  void resetTwoFactorState() {
    emit(
      state.copyWith(
        enableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
        disableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
      ),
    );
  }

  // ==================== LOGOUT ====================

  Future<void> logout() async {
    if (state.logout.isLoading) return;

    emit(state.copyWith(logout: BaseState<void>.loading()));

    try {
      await _logoutUseCase();

      await _sessionService.clearSession();

      if (isClosed) return;

      emit(state.copyWith(logout: BaseState<void>.success(null)));
    } catch (e, stackTrace) {
      debugPrint('Logout failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(state.copyWith(logout: BaseState<void>.error(e.toString())));
    }
  }

  void resetLogoutState() {
    emit(state.copyWith(logout: BaseState<void>.initial()));
  }
}
