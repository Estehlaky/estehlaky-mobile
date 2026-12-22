import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';

abstract class ProfileRepository {
  Future<BaseResponse<GetProfileEntity>> getProfile();

  Future<BaseResponse<UpdateProfileEntity>> updateProfile(
    UpdateProfileRequestModel request,
  );
  Future<BaseResponse<ChangePasswordEntity>> changePassword(
    ChangePasswordRequestModel request,
  );
}
