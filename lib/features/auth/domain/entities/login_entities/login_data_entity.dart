import 'package:estehlaky/features/auth/domain/entities/login_entities/login_user_entity.dart';

class LoginDataEntity {
  final bool twoFactorRequired;
  final String? challengeId;
  final DateTime? expiresAt;
  final String? accessToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;
  final LoginUserEntity? user;

  const LoginDataEntity({
    this.twoFactorRequired = false,
    this.challengeId,
    this.expiresAt,
    this.accessToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
    this.user,
  });
}
