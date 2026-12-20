import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/data/data_sources/contract/remote/devices_remote_data_source.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/devices_repository.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: DevicesRepository)
class DevicesRepositoryImpl implements DevicesRepository {
  final DevicesRemoteDataSource _remoteDataSource;

  DevicesRepositoryImpl(this._remoteDataSource);

  @override
  Future<BaseResponse<SessionsResponseEntity>> getSessions() async {
    try {
      final result = await _remoteDataSource.getSessions();
      if (!result.success) {
        return ErrorResponse(result.message);
      }
      return SuccessResponse<SessionsResponseEntity>(result.toEntity());
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  @override
  Future<BaseResponse<SessionActionEntity>> deleteSession(String id) async {
    try {
      final result = await _remoteDataSource.deleteSession(id);
      if (!result.success) {
        return ErrorResponse(result.message);
      }
      return SuccessResponse<SessionActionEntity>(result.toEntity());
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }
}
