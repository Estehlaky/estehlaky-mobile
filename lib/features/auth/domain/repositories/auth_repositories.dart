import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';

abstract class AuthRepositories {
  Future<BaseResponse<LoginResponseEntity>> login(LoginRequestEntity params);
}
