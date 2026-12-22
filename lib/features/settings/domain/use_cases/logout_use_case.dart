import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class LogoutUseCase {
  final SettingsRepository _repository;

  LogoutUseCase(this._repository);

  Future<void> call() async {
    await _repository.logout();
  }
}
