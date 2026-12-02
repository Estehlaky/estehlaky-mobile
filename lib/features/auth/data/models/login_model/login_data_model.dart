import 'package:estehlaky/features/auth/domain/entities/login_entities/login_data_entity.dart';
import 'package:json_annotation/json_annotation.dart';

import 'login_user_model.dart';

part 'login_data_model.g.dart';

@JsonSerializable()
class LoginDataModel {
  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final LoginUserModel user;

  const LoginDataModel({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.user,
  });

  factory LoginDataModel.fromJson(Map<String, dynamic> json) =>
      _$LoginDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDataModelToJson(this);

  LoginDataEntity toEntity() {
    return LoginDataEntity(
      accessToken: accessToken,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshToken: refreshToken,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
      user: user.toEntity(),
    );
  }
}
