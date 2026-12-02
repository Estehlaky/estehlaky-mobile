import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoginUseCase {
  final AuthRepositories _authRepositories;

  const LoginUseCase(this._authRepositories);

  Future<BaseResponse<LoginResponseEntity>> call(LoginRequestEntity params) {
    return _authRepositories.login(params);
  }
}
