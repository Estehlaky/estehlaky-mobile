import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/device_id/device_id_services.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/2fa/two_factor_request_model.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/data/models/register_model/register_request_model.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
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

  AuthRepositoryImpl(
    this._remoteDataSource,
    this._sessionService,
    this._deviceIdService,
  );

  // ==================== LOGIN ====================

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

      final responseModel = await _remoteDataSource.login(request);
      final loginEntity = responseModel.toEntity();
      final loginData = loginEntity.data;

      if (!loginEntity.success || loginData == null) {
        return ErrorResponse<LoginResponseEntity>(loginEntity.message);
      }
      if (loginData.twoFactorRequired) {
        return SuccessResponse<LoginResponseEntity>(loginEntity);
      }

      final accessToken = loginData.accessToken;
      final user = loginData.user;

      if (accessToken == null || accessToken.trim().isEmpty || user == null) {
        return ErrorResponse<LoginResponseEntity>('Invalid login response.');
      }

      await _saveSession(
        token: accessToken,
        accessTokenExpiresAt: loginData.accessTokenExpiresAt,
        refreshTokenExpiresAt: loginData.refreshTokenExpiresAt,
        id: user.id,
        email: user.email,
        phone: user.phone,
        fullName: user.fullName,
      );

      return SuccessResponse<LoginResponseEntity>(loginEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<LoginResponseEntity>(e);
    }
  }

  // ==================== REGISTER ====================

  // ==================== REGISTER ====================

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

      final responseModel = await _remoteDataSource.register(request);

      final registerEntity = responseModel.toEntity();
      final registerData = registerEntity.data;

      // Validate API response.
      if (!registerEntity.success || registerData == null) {
        return ErrorResponse<RegisterResponseEntity>(registerEntity.message);
      }

      final accessToken = registerData.accessToken;
      final user = registerData.user;

      // Validate access token.
      if (accessToken.trim().isEmpty || user.id.isEmpty) {
        return ErrorResponse<RegisterResponseEntity>(
          'Invalid registration response.',
        );
      }

      // Save authenticated session.
      await _saveSession(
        token: accessToken,
        accessTokenExpiresAt: registerData.accessTokenExpiresAt,
        refreshTokenExpiresAt: registerData.refreshTokenExpiresAt,
        id: user.id,
        email: user.email,
        phone: user.phone,
        fullName: user.fullName,
        twoFactorEnabled: false,
      );

      return SuccessResponse<RegisterResponseEntity>(registerEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<RegisterResponseEntity>(e);
    }
  }

  // ==================== FORGOT PASSWORD ====================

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
        return ErrorResponse<void>(
          response.message ?? 'Email is not registered',
        );
      }

      return SuccessResponse<void>(null);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<void>(e);
    }
  }

  // ==================== RESET PASSWORD ====================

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
        return ErrorResponse<void>(response.message);
      }

      return SuccessResponse<void>(null);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<void>(e);
    }
  }

  // ==================== VERIFY TWO FACTOR ====================

  @override
  Future<BaseResponse<LoginResponseEntity>> verifyTwoFactor(
    TwoFactorRequestEntity params,
  ) async {
    try {
      final deviceId = await _deviceIdService.getDeviceId();

      final request = TwoFactorRequestModel(
        email: params.email,
        phone: params.phone,
        twoFactorCode: params.twoFactorCode,
        challengeId: params.challengeId,
        deviceId: deviceId,
      );

      final responseModel = await _remoteDataSource.verifyTwoFactor(request);

      final responseEntity = responseModel.toEntity();
      final loginData = responseEntity.data;

      if (!responseEntity.success || loginData == null) {
        return ErrorResponse<LoginResponseEntity>(responseEntity.message);
      }

      final accessToken = loginData.accessToken;
      final user = loginData.user;

      if (loginData.twoFactorRequired ||
          accessToken == null ||
          accessToken.trim().isEmpty ||
          user == null) {
        return ErrorResponse<LoginResponseEntity>(
          'Invalid two-factor authentication response.',
        );
      }

      await _saveSession(
        token: accessToken,
        accessTokenExpiresAt: loginData.accessTokenExpiresAt,
        refreshTokenExpiresAt: loginData.refreshTokenExpiresAt,
        id: user.id,
        email: user.email,
        phone: user.phone,
        fullName: user.fullName,
        twoFactorEnabled: true,
      );

      return SuccessResponse<LoginResponseEntity>(responseEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<LoginResponseEntity>(e);
    }
  }

  // ==================== SAVE SESSION ====================

  Future<void> _saveSession({
    required String token,
    required String id,
    DateTime? accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
    String? email,
    String? phone,
    String? fullName,
    bool? twoFactorEnabled,
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('Cannot save session: access token is empty.');
    }
    // await _sessionService.saveAccessToken(
    //   token: token,
    //   accessTokenExpiresAt: DateTime.now().add(const Duration(minutes: 2)),
    //   refreshTokenExpiresAt: refreshTokenExpiresAt,
    // );
    await _sessionService.saveAccessToken(
      token: token,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
    );

    await _sessionService.saveUserData(
      id: id,
      email: email ?? '',
      phone: phone ?? '',
      fullName: fullName ?? '',
    );

    if (twoFactorEnabled != null) {
      await _sessionService.saveTwoFactorStatus(twoFactorEnabled);
    }

    final savedToken = await _sessionService.getToken();

    if (savedToken != token) {
      throw Exception(
        'Session saving failed: access token verification failed.',
      );
    }
  }
}
