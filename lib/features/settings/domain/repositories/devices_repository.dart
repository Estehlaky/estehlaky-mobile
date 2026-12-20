import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';

abstract class DevicesRepository {
  Future<BaseResponse<SessionsResponseEntity>> getSessions();

  Future<BaseResponse<SessionActionEntity>> deleteSession(String id);
}
