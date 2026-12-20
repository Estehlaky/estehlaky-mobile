import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'two_factor_disable_request_model.g.dart';

@JsonSerializable()
class TwoFactorDisableRequestModel {
  final String password;

  const TwoFactorDisableRequestModel({required this.password});

  factory TwoFactorDisableRequestModel.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorDisableRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$TwoFactorDisableRequestModelToJson(this);

  factory TwoFactorDisableRequestModel.fromEntity(
    TwoFactorDisableRequestEntity entity,
  ) {
    return TwoFactorDisableRequestModel(password: entity.password);
  }
}
