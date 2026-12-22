import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ChangePasswordUseCase {
  final ProfileRepository _repository;

  ChangePasswordUseCase(this._repository);

  Future<BaseResponse<ChangePasswordEntity>> call(
    ChangePasswordRequestModel request,
  ) {
    return _repository.changePassword(request);
  }
}
