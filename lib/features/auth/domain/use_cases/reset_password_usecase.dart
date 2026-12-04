import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/auth/domain/repositories/auth_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class ResetPasswordUseCase {
  final AuthRepositories _repository;

  ResetPasswordUseCase(this._repository);

  Future<BaseResponse<void>> execute({
    required String email,
    String? phone,
    required String otp,
    required String newPassword,
  }) {
    return _repository.resetPassword(
      email: email,
      phone: phone,
      otp: otp,
      newPassword: newPassword,
    );
  }
}
