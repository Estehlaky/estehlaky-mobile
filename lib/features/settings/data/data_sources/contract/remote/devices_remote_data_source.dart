import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';

abstract class DevicesRemoteDataSource {
  Future<SessionsResponseModel> getSessions();

  Future<SessionActionModel> deleteSession(String id);
}
