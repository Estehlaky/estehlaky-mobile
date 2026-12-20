import 'package:dio/dio.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/request_email_confirmation_response_model.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_action_response_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'settings_api_client.g.dart';

@singleton
@RestApi()
abstract class SettingsApiClient {
  @factoryMethod
  factory SettingsApiClient(Dio dio) = _SettingsApiClient;
  @POST('/api/v1/me/request-email-confirmation')
  Future<RequestEmailConfirmationResponseModel> requestEmailConfirmation();
  @POST('/api/v1/me/verify-email')
  Future<RequestEmailConfirmationResponseModel> verifyEmail(
    @Body() VerifyEmailRequestModel request,
  );
  @POST(Endpoints.enableTwoFactor)
  Future<TwoFactorActionResponseModel> enableTwoFactor();
  @POST(Endpoints.disableTwoFactor)
  Future<TwoFactorActionResponseModel> disableTwoFactor(
    @Body() TwoFactorDisableRequestModel request,
  );
}
