import 'package:estehlaky/core/constant/app_constants.dart';
import 'package:estehlaky/features/settings/data/client/settings_api_client.dart';
import 'package:estehlaky/features/settings/data/data_sources/contract/remote/settings_remote_data_source.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: SettingsRemoteDataSource)
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final SettingsApiClient _settingsApiClient;

  SettingsRemoteDataSourceImpl(this._settingsApiClient);

  @override
  Future<RequestEmailConfirmationResponseModel>
  requestEmailConfirmation() async {
    return await _settingsApiClient.requestEmailConfirmation();
  }

  @override
  Future<RequestEmailConfirmationResponseModel> verifyEmail(
    VerifyEmailRequestModel request,
  ) async {
    return await _settingsApiClient.verifyEmail(request);
  }

  @override
  Future<TwoFactorActionResponseModel> enableTwoFactor() async {
    return await _settingsApiClient.enableTwoFactor();
  }

  @override
  Future<TwoFactorActionResponseModel> disableTwoFactor(
    TwoFactorDisableRequestModel request,
  ) async {
    return await _settingsApiClient.disableTwoFactor(request);
  }

  @override
  Future<void> logout() async {
    await _settingsApiClient.logout(AppConstants.httprequestxml);
  }
}
