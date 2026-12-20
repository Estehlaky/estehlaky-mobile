import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'two_factor_action_response_model.g.dart';

@JsonSerializable()
class TwoFactorActionResponseModel {
  final bool success;
  final int statusCode;
  final String message;

  const TwoFactorActionResponseModel({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory TwoFactorActionResponseModel.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorActionResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$TwoFactorActionResponseModelToJson(this);

  TwoFactorActionEntity toEntity() {
    return TwoFactorActionEntity(
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
