import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';

abstract class ProfileRemoteDataSource {
  Future<GetProfileResponseModel> getProfile();

  Future<UpdateProfileResponseModel> updateProfile(
    UpdateProfileRequestModel request,
  );
  Future<ChangePasswordResponseModel> changePassword(
    ChangePasswordRequestModel request,
  );
}
