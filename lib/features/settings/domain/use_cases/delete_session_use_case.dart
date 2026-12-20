import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:injectable/injectable.dart';

import '../repositories/devices_repository.dart';

@injectable
class DeleteSessionUseCase {
  final DevicesRepository _repository;

  DeleteSessionUseCase(this._repository);

  Future<BaseResponse<SessionActionEntity>> call(String id) {
    return _repository.deleteSession(id);
  }
}
