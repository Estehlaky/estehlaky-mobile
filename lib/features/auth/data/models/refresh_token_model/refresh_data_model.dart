import 'package:estehlaky/features/auth/data/models/login_model/login_user_model.dart';
import 'package:estehlaky/features/auth/domain/entities/refresh_token%20entities/refresh_data_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'refresh_data_model.g.dart';

@JsonSerializable()
class RefreshDataModel {
  final bool twoFactorRequired;
  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;
  final LoginUserModel? user;

  const RefreshDataModel({
    this.twoFactorRequired = false,
    required this.accessToken,
    required this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
    this.user,
  });

  factory RefreshDataModel.fromJson(Map<String, dynamic> json) =>
      _$RefreshDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$RefreshDataModelToJson(this);

  RefreshDataEntity toEntity() {
    return RefreshDataEntity(
      twoFactorRequired: twoFactorRequired,
      accessToken: accessToken,
      accessTokenExpiresAt: accessTokenExpiresAt,
      refreshTokenExpiresAt: refreshTokenExpiresAt,
    );
  }
}
