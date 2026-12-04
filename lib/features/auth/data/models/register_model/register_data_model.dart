import 'package:estehlaky/features/auth/data/models/register_model/register_user_model.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_data_entity.dart';

part 'register_data_model.g.dart';

@JsonSerializable()
class RegisterDataModel {
  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final RegisterUserModel user;

  const RegisterDataModel({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.user,
  });

  factory RegisterDataModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterDataModelToJson(this);

  RegisterDataEntity toEntity() {
    return RegisterDataEntity(
      accessToken: accessToken,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshToken: refreshToken,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
      user: user.toEntity(),
    );
  }
}
