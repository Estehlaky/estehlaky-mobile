import 'package:estehlaky/features/profile/data/client/profile_api_client.dart';
import 'package:estehlaky/features/profile/data/data_sources/contract/remote/profile_remote_data_source.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ProfileApiClient _apiClient;

  ProfileRemoteDataSourceImpl(this._apiClient);

  @override
  Future<GetProfileResponseModel> getProfile() {
    return _apiClient.getProfile();
  }

  @override
  Future<UpdateProfileResponseModel> updateProfile(
    UpdateProfileRequestModel request,
  ) {
    return _apiClient.updateProfile(request);
  }

  @override
  Future<ChangePasswordResponseModel> changePassword(
    ChangePasswordRequestModel request,
  ) {
    return _apiClient.changePassword(request);
  }
}
