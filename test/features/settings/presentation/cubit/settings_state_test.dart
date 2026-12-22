import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class FakeRequestEmailConfirmation extends Fake
    implements RequestEmailConfirmationEntity {}

class FakeTwoFactorAction extends Fake implements TwoFactorActionEntity {}

void main() {
  group('SettingsState', () {
    test('initial creates all states with initial values', () {
      final state = SettingsState.initial();

      expect(state.requestEmailConfirmation.data, isNull);
      expect(state.verifyEmail.data, isNull);
      expect(state.emailVerificationStatus.data, isNull);
      expect(state.enableTwoFactor.data, isNull);
      expect(state.disableTwoFactor.data, isNull);
      expect(state.twoFactorStatus.data, isNull);
    });

    test('copyWith updates requestEmailConfirmation', () {
      final response = FakeRequestEmailConfirmation();

      final state = SettingsState.initial().copyWith(
        requestEmailConfirmation:
            BaseState<RequestEmailConfirmationEntity>.success(response),
      );

      expect(state.requestEmailConfirmation.data, response);
    });

    test('copyWith updates verifyEmail', () {
      final response = FakeRequestEmailConfirmation();

      final state = SettingsState.initial().copyWith(
        verifyEmail: BaseState<RequestEmailConfirmationEntity>.success(
          response,
        ),
      );

      expect(state.verifyEmail.data, response);
    });

    test('copyWith updates emailVerificationStatus', () {
      final state = SettingsState.initial().copyWith(
        emailVerificationStatus: BaseState<bool>.success(true),
      );

      expect(state.emailVerificationStatus.data, true);
    });

    test('copyWith updates enableTwoFactor', () {
      final action = FakeTwoFactorAction();

      final state = SettingsState.initial().copyWith(
        enableTwoFactor: BaseState<TwoFactorActionEntity>.success(action),
      );

      expect(state.enableTwoFactor.data, action);
    });

    test('copyWith updates disableTwoFactor', () {
      final action = FakeTwoFactorAction();

      final state = SettingsState.initial().copyWith(
        disableTwoFactor: BaseState<TwoFactorActionEntity>.success(action),
      );

      expect(state.disableTwoFactor.data, action);
    });

    test('copyWith updates twoFactorStatus', () {
      final state = SettingsState.initial().copyWith(
        twoFactorStatus: BaseState<bool>.success(true),
      );

      expect(state.twoFactorStatus.data, true);
    });

    test('copyWith preserves values when arguments are null', () {
      final email = FakeRequestEmailConfirmation();
      final action = FakeTwoFactorAction();

      final original = SettingsState(
        requestEmailConfirmation:
            BaseState<RequestEmailConfirmationEntity>.success(email),
        verifyEmail: BaseState<RequestEmailConfirmationEntity>.success(email),
        emailVerificationStatus: BaseState<bool>.success(true),
        enableTwoFactor: BaseState<TwoFactorActionEntity>.success(action),
        disableTwoFactor: BaseState<TwoFactorActionEntity>.success(action),
        twoFactorStatus: BaseState<bool>.success(true),
        logout: BaseState<void>.success(null),
      );

      expect(original.copyWith(), original);
    });

    test('states with equal values are equal', () {
      expect(SettingsState.initial(), SettingsState.initial());
    });
  });
}
