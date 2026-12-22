import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';

class SettingsState extends Equatable {
  final BaseState<RequestEmailConfirmationEntity> requestEmailConfirmation;
  final BaseState<RequestEmailConfirmationEntity> verifyEmail;

  // Email verification status
  final BaseState<bool> emailVerificationStatus;

  // Two-factor authentication
  final BaseState<TwoFactorActionEntity> enableTwoFactor;
  final BaseState<TwoFactorActionEntity> disableTwoFactor;
  final BaseState<bool> twoFactorStatus;

  // Logout
  final BaseState<void> logout;

  const SettingsState({
    required this.requestEmailConfirmation,
    required this.verifyEmail,
    required this.emailVerificationStatus,
    required this.enableTwoFactor,
    required this.disableTwoFactor,
    required this.twoFactorStatus,
    required this.logout,
  });

  SettingsState.initial()
    : this(
        requestEmailConfirmation:
            BaseState<RequestEmailConfirmationEntity>.initial(),
        verifyEmail: BaseState<RequestEmailConfirmationEntity>.initial(),
        emailVerificationStatus: BaseState<bool>.initial(),
        enableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
        disableTwoFactor: BaseState<TwoFactorActionEntity>.initial(),
        twoFactorStatus: BaseState<bool>.initial(),
        logout: BaseState<void>.initial(),
      );

  SettingsState copyWith({
    BaseState<RequestEmailConfirmationEntity>? requestEmailConfirmation,
    BaseState<RequestEmailConfirmationEntity>? verifyEmail,
    BaseState<bool>? emailVerificationStatus,
    BaseState<TwoFactorActionEntity>? enableTwoFactor,
    BaseState<TwoFactorActionEntity>? disableTwoFactor,
    BaseState<bool>? twoFactorStatus,
    BaseState<void>? logout,
  }) {
    return SettingsState(
      requestEmailConfirmation:
          requestEmailConfirmation ?? this.requestEmailConfirmation,
      verifyEmail: verifyEmail ?? this.verifyEmail,
      emailVerificationStatus:
          emailVerificationStatus ?? this.emailVerificationStatus,
      enableTwoFactor: enableTwoFactor ?? this.enableTwoFactor,
      disableTwoFactor: disableTwoFactor ?? this.disableTwoFactor,
      twoFactorStatus: twoFactorStatus ?? this.twoFactorStatus,
      logout: logout ?? this.logout,
    );
  }

  @override
  List<Object?> get props => [
    requestEmailConfirmation,
    verifyEmail,
    emailVerificationStatus,
    enableTwoFactor,
    disableTwoFactor,
    twoFactorStatus,
    logout,
  ];
}
