import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';

abstract class SettingsRepository {
  Future<BaseResponse<RequestEmailConfirmationEntity>>
  requestEmailConfirmation();
  Future<BaseResponse<RequestEmailConfirmationEntity>> verifyEmail(
    VerifyEmailRequestEntity request,
  );
  Future<BaseResponse<TwoFactorActionEntity>> enableTwoFactor();
  Future<BaseResponse<TwoFactorActionEntity>> disableTwoFactor(
    TwoFactorDisableRequestEntity request,
  );
  Future<void> logout();
}
