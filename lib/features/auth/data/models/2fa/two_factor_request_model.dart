import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/domain/entities/2fa/two_factor_request_entity.dart';

part 'two_factor_request_model.g.dart';

@JsonSerializable()
class TwoFactorRequestModel {
  @JsonKey(includeIfNull: true)
  final String? email;

  @JsonKey(includeIfNull: true)
  final String? phone;

  final String twoFactorCode;
  final String challengeId;

  @JsonKey(includeIfNull: true)
  final String? deviceId;

  const TwoFactorRequestModel({
    this.email,
    this.phone,
    required this.twoFactorCode,
    required this.challengeId,
    this.deviceId,
  });

  factory TwoFactorRequestModel.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$TwoFactorRequestModelToJson(this);

  factory TwoFactorRequestModel.fromEntity(TwoFactorRequestEntity entity) {
    return TwoFactorRequestModel(
      email: entity.email,
      phone: entity.phone,
      twoFactorCode: entity.twoFactorCode,
      challengeId: entity.challengeId,
      deviceId: entity.deviceId,
    );
  }
}
