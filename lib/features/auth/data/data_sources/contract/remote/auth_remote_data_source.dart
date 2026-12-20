import 'package:estehlaky/features/auth/data/models/2fa/two_factor_request_model.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_response_model.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_request_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel request);

  Future<RegisterResponseModel> register(RegisterRequestModel request);

  Future<ForgetPasswordResponseDto> forgotPassword({
    required String email,
    String? phone,
  });

  Future<ResetPasswordResponseDto> resetPassword({
    required String email,
    String? phone,
    required String otp,
    required String newPassword,
  });
  Future<TwoFactorResponseModel> verifyTwoFactor(TwoFactorRequestModel request);
  Future<RefreshResponseModel> refreshToken(RefreshRequestModel request);
}
