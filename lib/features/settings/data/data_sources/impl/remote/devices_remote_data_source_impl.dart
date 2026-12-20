import 'package:estehlaky/features/settings/data/data_sources/contract/remote/devices_remote_data_source.dart';
import 'package:estehlaky/features/settings/data/client/devices_api_service.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: DevicesRemoteDataSource)
class DevicesRemoteDataSourceImpl implements DevicesRemoteDataSource {
  final DevicesApiService _apiService;

  DevicesRemoteDataSourceImpl(this._apiService);

  @override
  Future<SessionsResponseModel> getSessions() async {
    return await _apiService.getSessions();
  }

  @override
  Future<SessionActionModel> deleteSession(String id) async {
    return await _apiService.deleteSession(id);
  }
}
