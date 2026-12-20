import 'package:dio/dio.dart';
import 'package:estehlaky/core/constant/app_constants.dart';
import 'package:estehlaky/core/constant/endpoints.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_request_model.dart';
import 'package:estehlaky/features/auth/data/models/refresh_token_model/refresh_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_refresh_api_client.g.dart';

@singleton
@RestApi()
abstract class AuthRefreshApiClient {
  @factoryMethod
  factory AuthRefreshApiClient(@Named(AppConstants.refreshDioName) Dio dio) =
      _AuthRefreshApiClient;

  @POST(Endpoints.refreshToken)
  Future<RefreshResponseModel> refreshToken(
    @Body() RefreshRequestModel request,
  );
}
