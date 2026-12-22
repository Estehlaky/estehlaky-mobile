import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class UpdateProfileUseCase {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<BaseResponse<UpdateProfileEntity>> call(
    UpdateProfileRequestModel request,
  ) async {
    return await _repository.updateProfile(request);
  }
}
