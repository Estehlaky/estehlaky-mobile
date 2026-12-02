import 'package:equatable/equatable.dart';

import 'login_user_entity.dart';

class LoginDataEntity extends Equatable {
  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final LoginUserEntity user;

  const LoginDataEntity({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.user,
  });

  @override
  List<Object> get props => [
    accessToken,
    accessTokenExpiresAt,
    refreshToken,
    refreshTokenExpiresAt,
    user,
  ];
}
