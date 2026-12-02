import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/device_id/device_id_services.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_request_model.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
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
}
