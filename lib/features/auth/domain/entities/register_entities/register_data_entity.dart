import 'package:equatable/equatable.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_user_entity.dart';

class RegisterDataEntity extends Equatable {
  final String accessToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;
  final RegisterUserEntity user;

  const RegisterDataEntity({
    required this.accessToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
    required this.user,
  });

  @override
  List<Object?> get props => [
    accessToken,
    accessTokenExpiresAt,
    refreshTokenExpiresAt,
    user,
  ];
}
