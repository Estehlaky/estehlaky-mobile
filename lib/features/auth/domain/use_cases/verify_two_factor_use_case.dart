import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class VerifyTwoFactorUseCase {
  final AuthRepositories _authRepositories;

  VerifyTwoFactorUseCase(this._authRepositories);

  Future<BaseResponse<LoginResponseEntity>> call(
    TwoFactorRequestEntity params,
  ) {
    return _authRepositories.verifyTwoFactor(params);
  }
}
