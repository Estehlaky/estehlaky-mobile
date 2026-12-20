import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class VerifyEmailUseCase {
  final SettingsRepository _repository;

  VerifyEmailUseCase(this._repository);

  Future<BaseResponse<RequestEmailConfirmationEntity>> call(
    VerifyEmailRequestEntity request,
  ) {
    return _repository.verifyEmail(request);
  }
}
