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
    emit(state.copyWith(requestEmailConfirmation: BaseState.loading()));

    try {
      final result = await _requestEmailConfirmationUseCase();

      switch (result) {
        case SuccessResponse<RequestEmailConfirmationEntity>():
          final data = result.data;

          emit(
            state.copyWith(
              requestEmailConfirmation: data != null
                  ? BaseState.success(data)
                  : BaseState.error('No data received'),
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
    } catch (e) {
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
    emit(state.copyWith(verifyEmail: BaseState.loading()));

    try {
      final result = await _verifyEmailUseCase(
        VerifyEmailRequestEntity(otp: otp),
      );

      switch (result) {
        case SuccessResponse<RequestEmailConfirmationEntity>():
          final data = result.data;

          if (data == null) {
            emit(
              state.copyWith(
                verifyEmail: BaseState.error(
                  'No verification response received',
                ),
              ),
            );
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
    } catch (e) {
      emit(state.copyWith(verifyEmail: BaseState.error(e.toString())));
    }
  }

  bool _isEmailAlreadyConfirmed(String message) {
    final normalizedMessage = message.toLowerCase();

    return normalizedMessage.contains('auth.emailalreadyconfirmed') ||
        normalizedMessage.contains('already confirmed');
  }

  Future<void> checkEmailVerificationStatus() async {
    emit(state.copyWith(emailVerificationStatus: BaseState.loading()));

    try {
      final result = await _requestEmailConfirmationUseCase();

      switch (result) {
        case SuccessResponse<RequestEmailConfirmationEntity>():
          emit(
            state.copyWith(
              emailVerificationStatus: BaseState<bool>.success(false),
            ),
          );

        case ErrorResponse<RequestEmailConfirmationEntity>():
          final isVerified = _isEmailAlreadyConfirmed(result.errorMessage);

          emit(
            state.copyWith(
              emailVerificationStatus: BaseState<bool>.success(isVerified),
            ),
          );
      }
    } catch (e) {
      final isVerified = _isEmailAlreadyConfirmed(e.toString());

      emit(
        state.copyWith(
          emailVerificationStatus: isVerified
              ? BaseState<bool>.success(true)
              : BaseState<bool>.error(e.toString()),
        ),
      );
    }
  }

  // ==================== TWO FACTOR AUTHENTICATION ====================

  // Load the saved 2FA status when opening Security & Privacy.
  Future<void> loadTwoFactorStatus() async {
    emit(state.copyWith(twoFactorStatus: BaseState<bool>.loading()));

    try {
      final isEnabled = await _sessionService.getTwoFactorStatus();

      emit(state.copyWith(twoFactorStatus: BaseState<bool>.success(isEnabled)));
    } catch (e) {
      debugPrint('Failed to load 2FA status: $e');

      emit(state.copyWith(twoFactorStatus: BaseState<bool>.success(false)));
    }
  }

  // Persist the status without treating a storage failure
  // as a failure of the backend operation.
  Future<void> _saveTwoFactorStatus(bool isEnabled) async {
    try {
      await _sessionService.saveTwoFactorStatus(isEnabled);
    } catch (e) {
      debugPrint('Failed to save 2FA status: $e');
    }
  }

  Future<void> enableTwoFactor() async {
    emit(
      state.copyWith(
        enableTwoFactor: BaseState<TwoFactorActionEntity>.loading(),
      ),
    );

    try {
      final result = await _enableTwoFactorUseCase();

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
    } catch (e) {
      final errorMessage = e.toString().toLowerCase();

      if (errorMessage.contains('already enabled')) {
        await _saveTwoFactorStatus(true);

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
    emit(
      state.copyWith(
        disableTwoFactor: BaseState<TwoFactorActionEntity>.loading(),
      ),
    );

    try {
      final result = await _disableTwoFactorUseCase(
        TwoFactorDisableRequestEntity(password: password),
      );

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
    } catch (e) {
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

  // ==================== LOGOUT ====================

  Future<void> logout() async {
    emit(state.copyWith(logout: BaseState<void>.loading()));

    try {
      // 1. Call logout API.
      await _logoutUseCase();

      // 2. Clear local session.
      await _sessionService.clearSession();

      // 3. Emit success.
      emit(state.copyWith(logout: BaseState<void>.success(null)));
    } catch (e) {
      debugPrint('Logout failed: $e');

      emit(state.copyWith(logout: BaseState<void>.error(e.toString())));
    }
  }

  void resetLogoutState() {
    emit(state.copyWith(logout: BaseState<void>.initial()));
  }
}
