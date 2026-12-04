import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/device_id/device_id_services.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';

import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';

import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';

import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: AuthRepositories)
class AuthRepositoryImpl implements AuthRepositories {
  final AuthRemoteDataSource _remoteDataSource;
  final SessionService _sessionService;
  final DeviceIdService _deviceIdService;

  const AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._sessionService,
    required this._deviceIdService,
  });

  // Login
  @override
  Future<BaseResponse<LoginResponseEntity>> login(
    LoginRequestEntity params,
  ) async {
    try {
      final deviceId = await _deviceIdService.getDeviceId();

      final request = LoginRequestModel(
        email: params.email,
        phone: params.phone,
        password: params.password,
        deviceId: deviceId,
      );

      final response = await _remoteDataSource.login(request);
      final loginEntity = response.toEntity();

      final loginData = loginEntity.data;

      if (loginData == null) {
        throw Exception('Login response data is empty');
      }

      await _sessionService.saveTokens(
        token: loginData.accessToken,
        refreshToken: loginData.refreshToken,
      );

      return SuccessResponse(loginEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  // Register
  @override
  Future<BaseResponse<RegisterResponseEntity>> register(
    RegisterRequestEntity params,
  ) async {
    try {
      final deviceId = await _deviceIdService.getDeviceId();

      final request = RegisterRequestModel(
        email: params.email,
        password: params.password,
        phone: params.phone,
        fullName: params.fullName,
        language: params.language,
        deviceId: deviceId,
      );

      final response = await _remoteDataSource.register(request);
      final registerEntity = response.toEntity();

      final registerData = registerEntity.data;

      if (registerData == null) {
        throw Exception('Register response data is empty');
      }

      await _sessionService.saveTokens(
        token: registerData.accessToken,
        refreshToken: registerData.refreshToken,
      );

      return SuccessResponse(registerEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  @override
  Future<BaseResponse<void>> forgotPassword({
    required String email,
    String? phone,
  }) async {
    try {
      final response = await _remoteDataSource.forgotPassword(
        email: email,
        phone: phone,
      );

      if (!response.success) {
        return ErrorResponse(response.message ?? 'Email is not registered');
      }

      return SuccessResponse(null);
    } on Exception catch (exception) {
      return ApiErrorHandler.handleException<void>(exception);
    }
  }

  @override
  Future<BaseResponse<void>> resetPassword({
    required String email,
    String? phone,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await _remoteDataSource.resetPassword(
        email: email,
        phone: phone,
        otp: otp,
        newPassword: newPassword,
      );

      if (!response.success) {
        return ErrorResponse(response.message);
      }

      return SuccessResponse(null);
    } on Exception catch (exception) {
      return ApiErrorHandler.handleException<void>(exception);
    }
  }

  // @override
  // Future<BaseResponse<Map<String, dynamic>>> verifyOtp({
  //   required String email,
  //   required String otp,
  // }) async {
  //   try {
  //     VerifyOtpResponseDto verifyOtpResponse = await _remoteDataSource
  //         .verifyOtp(email: email, otp: otp);

  //     return SuccessResponse<Map<String, dynamic>>(verifyOtpResponse.data);
  //   } on Exception catch (exception) {
  //     return ApiErrorHandler.handleException<Map<String, dynamic>>(exception);
  //   }
  // }
}
