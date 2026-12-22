import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';

abstract class SettingsRemoteDataSource {
  Future<RequestEmailConfirmationResponseModel> requestEmailConfirmation();
  Future<RequestEmailConfirmationResponseModel> verifyEmail(
    VerifyEmailRequestModel request,
  );
  Future<TwoFactorActionResponseModel> enableTwoFactor();
  Future<TwoFactorActionResponseModel> disableTwoFactor(
    TwoFactorDisableRequestModel request,
  );
  Future<void> logout();
}
