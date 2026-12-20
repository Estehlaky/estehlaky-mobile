import 'package:equatable/equatable.dart';

import 'login_user_entity.dart';

class LoginDataEntity extends Equatable {
  final bool twoFactorRequired;
  final String? challengeId;
  final DateTime? expiresAt;
  final String? accessToken;
  final DateTime? accessTokenExpiresAt;
  final LoginUserEntity? user;

  const LoginDataEntity({
    this.twoFactorRequired = false,
    this.challengeId,
    this.expiresAt,
    this.accessToken,
    this.accessTokenExpiresAt,
    this.user,
  });

  @override
  List<Object?> get props => [
    twoFactorRequired,
    challengeId,
    expiresAt,
    accessToken,
    accessTokenExpiresAt,
    user,
  ];
}
