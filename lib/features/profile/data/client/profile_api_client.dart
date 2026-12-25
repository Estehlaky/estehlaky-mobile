import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/get_profile_response_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'profile_api_client.g.dart';

@singleton
@RestApi()
abstract class ProfileApiClient {
  @factoryMethod
  factory ProfileApiClient(Dio dio) = _ProfileApiClient;

  @GET(Endpoints.getProfile)
  Future<GetProfileResponseModel> getProfile();

  // Keep your existing PUT endpoint.
  @PUT(Endpoints.updateProfile)
  Future<UpdateProfileResponseModel> updateProfile(
    @Body() UpdateProfileRequestModel request,
  );
  @POST(Endpoints.changePassword)
  Future<ChangePasswordResponseModel> changePassword(
    @Body() ChangePasswordRequestModel request,
  );
}
