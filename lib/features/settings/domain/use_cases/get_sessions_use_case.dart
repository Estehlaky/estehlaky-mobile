import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';
import 'package:injectable/injectable.dart';

import '../repositories/devices_repository.dart';

@injectable
class GetSessionsUseCase {
  final DevicesRepository _repository;

  GetSessionsUseCase(this._repository);

  Future<BaseResponse<SessionsResponseEntity>> call() {
    return _repository.getSessions();
  }
}
