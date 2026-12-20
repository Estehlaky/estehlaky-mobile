import 'package:equatable/equatable.dart';

class RefreshDataEntity extends Equatable {
  final bool twoFactorRequired;
  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  const RefreshDataEntity({
    required this.twoFactorRequired,
    required this.accessToken,
    required this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
  });

  @override
  List<Object?> get props => [
    twoFactorRequired,
    accessToken,
    accessTokenExpiresAt,
    refreshTokenExpiresAt,
  ];
}
