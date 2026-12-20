import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class RequestEmailConfirmationUseCase {
  final SettingsRepository _repository;

  RequestEmailConfirmationUseCase(this._repository);

  Future<BaseResponse<RequestEmailConfirmationEntity>> call() {
    return _repository.requestEmailConfirmation();
  }
}
