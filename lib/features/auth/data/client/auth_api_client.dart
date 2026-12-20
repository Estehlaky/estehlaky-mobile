import 'package:dio/dio.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_request_model.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_response_model.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api_client.g.dart';

@singleton
@RestApi()
abstract class AuthApiClient {
  @factoryMethod
  factory AuthApiClient(Dio dio) = _AuthApiClient;
  @POST(Endpoints.login)
  Future<HttpResponse<LoginResponseModel>> login(
    @Body() LoginRequestModel request,
  );
  @POST(Endpoints.register)
  Future<RegisterResponseModel> register(@Body() RegisterRequestModel request);
  @POST(Endpoints.forgetPassword)
  Future<ForgetPasswordResponseDto> forgotPassword(
    @Body() ForgetPasswordRequestDto request,
  );

  @POST(Endpoints.resetPassword)
  Future<ResetPasswordResponseDto> resetPassword(
    @Body() ResetPasswordRequestDto request,
  );

  @POST(Endpoints.twoFactorLogin)
  Future<TwoFactorResponseModel> verifyTwoFactor(
    @Body() TwoFactorRequestModel request,
  );
}
