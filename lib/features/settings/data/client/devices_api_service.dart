import 'package:dio/dio.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/session_action_model.dart';
import 'package:estehlaky/features/settings/data/models/sessions_models/sessions_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'devices_api_service.g.dart';

@singleton
@RestApi()
abstract class DevicesApiService {
  @factoryMethod
  factory DevicesApiService(Dio dio) = _DevicesApiService;

  @GET('/api/v1/me/sessions')
  Future<SessionsResponseModel> getSessions();

  @DELETE('/api/v1/me/sessions/{id}')
  Future<SessionActionModel> deleteSession(@Path('id') String id);
}
