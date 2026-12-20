import 'dart:developer';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/client/auth_refresh_api_client.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_request_model.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_response_model.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_request_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthApiClient _apiClient;
  final AuthRefreshApiClient _refreshApiClient;
  final CookieJar _cookieJar;

  const AuthRemoteDataSourceImpl({
    required this._apiClient,
    required this._refreshApiClient,
    required this._cookieJar,
  });

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final response = await _apiClient.login(request);

    final hasCookie = response.response.headers.value('set-cookie') != null;

    log('Login Set-Cookie received: $hasCookie', name: 'AuthCookieDebug');

    final refreshUri = Uri.parse(
      '${Endpoints.baseUrl}${Endpoints.refreshToken}',
    );
    final cookies = await _cookieJar.loadForRequest(refreshUri);
    final hasRefreshCookie = cookies.any(
      (cookie) => cookie.name == '__Secure-rt',
    );

    log(
      'Login refresh cookie stored: $hasRefreshCookie',
      name: 'AuthCookieDebug',
    );

    return response.data;
  }

  @override
  Future<RegisterResponseModel> register(RegisterRequestModel request) {
    return _apiClient.register(request);
  }

  @override
  Future<ForgetPasswordResponseDto> forgotPassword({
    required String email,
    String? phone,
  }) {
    final request = ForgetPasswordRequestDto(email: email, phone: phone);

    return _apiClient.forgotPassword(request);
  }

  @override
  Future<ResetPasswordResponseDto> resetPassword({
    required String email,
    String? phone,
    required String otp,
    required String newPassword,
  }) {
    final request = ResetPasswordRequestDto(
      email: email,
      phone: phone,
      otp: otp,
      newPassword: newPassword,
    );

    return _apiClient.resetPassword(request);
  }

  @override
  Future<TwoFactorResponseModel> verifyTwoFactor(
    TwoFactorRequestModel request,
  ) {
    return _apiClient.verifyTwoFactor(request);
  }

  @override
  Future<RefreshResponseModel> refreshToken(RefreshRequestModel request) {
    return _refreshApiClient.refreshToken(request);
  }
}
