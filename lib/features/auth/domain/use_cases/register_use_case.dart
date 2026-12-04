import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class RegisterUseCase {
  final AuthRepositories _authRepositories;

  const RegisterUseCase(this._authRepositories);

  Future<BaseResponse<RegisterResponseEntity>> call(
    RegisterRequestEntity params,
  ) async {
    return await _authRepositories.register(params);
  }
}
