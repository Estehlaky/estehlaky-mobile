import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_data_entity.dart';

import 'login_user_model.dart';

part 'login_data_model.g.dart';

@JsonSerializable()
class LoginDataModel {
  final bool twoFactorRequired;
  final String? challenge;
  final DateTime? expiresAt;
  final String? accessToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;
  final LoginUserModel? user;

  const LoginDataModel({
    this.twoFactorRequired = false,
    this.challenge,
    this.expiresAt,
    this.accessToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
    this.user,
  });

  factory LoginDataModel.fromJson(Map<String, dynamic> json) =>
      _$LoginDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDataModelToJson(this);

  LoginDataEntity toEntity() {
    return LoginDataEntity(
      twoFactorRequired: twoFactorRequired,
      challengeId: challenge,
      expiresAt: expiresAt,
      accessToken: accessToken,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
      user: user?.toEntity(),
    );
  }
}
