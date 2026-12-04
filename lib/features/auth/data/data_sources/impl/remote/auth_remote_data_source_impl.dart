import 'package:estehlaky/features/auth/data/client/auth_api_client.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/forget_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_request_dto.dart';
import 'package:estehlaky/features/auth/data/models/forget_password_models/reset_password_response_dto.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_response_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_response_model.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthApiClient _apiClient;

  const AuthRemoteDataSourceImpl({required this._apiClient});

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) {
    return _apiClient.login(request);
  }

  @override
  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    return await _apiClient.register(request);
  }

  @override
  Future<ForgetPasswordResponseDto> forgotPassword({
    required String email,
    String? phone,
  }) {
    final request = ForgetPasswordRequestDto(email: email, phone: null);

    return _apiClient.forgotPassword(request);
  }
  // @override
  // Future<VerifyOtpResponseDto> verifyOtp({
  //   required String email,
  //   required String otp,
  // }) {
  //   final request = VerifyOtpRequestDto(email: email, otp: otp);

  //   return _apiClient.verifyOtp(request);
  // }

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
}
