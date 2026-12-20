import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';

abstract class AuthRepositories {
  Future<BaseResponse<LoginResponseEntity>> login(LoginRequestEntity params);
  Future<BaseResponse<RegisterResponseEntity>> register(
    RegisterRequestEntity params,
  );

  Future<BaseResponse<void>> forgotPassword({
    required String email,
    String? phone,
  });

  Future<BaseResponse<void>> resetPassword({
    required String email,
    String? phone,
    required String otp,
    required String newPassword,
  });
  Future<BaseResponse<LoginResponseEntity>> verifyTwoFactor(
    TwoFactorRequestEntity params,
  );
}
