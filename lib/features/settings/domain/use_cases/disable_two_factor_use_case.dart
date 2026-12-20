import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class DisableTwoFactorUseCase {
  final SettingsRepository _settingsRepository;

  DisableTwoFactorUseCase(this._settingsRepository);

  Future<BaseResponse<TwoFactorActionEntity>> call(
    TwoFactorDisableRequestEntity request,
  ) {
    return _settingsRepository.disableTwoFactor(request);
  }
}
