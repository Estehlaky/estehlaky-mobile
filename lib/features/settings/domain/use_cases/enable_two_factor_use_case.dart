import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';

@injectable
class EnableTwoFactorUseCase {
  final SettingsRepository _settingsRepository;

  EnableTwoFactorUseCase(this._settingsRepository);

  Future<BaseResponse<TwoFactorActionEntity>> call() {
    return _settingsRepository.enableTwoFactor();
  }
}
