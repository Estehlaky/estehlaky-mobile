import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';

import 'package:injectable/injectable.dart';

@injectable
class ForgetPasswordUseCase {
  final AuthRepositories _repository;

  ForgetPasswordUseCase(this._repository);

  Future<BaseResponse<void>> execute({required String email}) {
    return _repository.forgotPassword(email: email, phone: null);
  }
}
