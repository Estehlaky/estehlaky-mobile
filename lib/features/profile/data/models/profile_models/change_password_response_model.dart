import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'change_password_response_model.g.dart';

@JsonSerializable()
class ChangePasswordResponseModel {
  final bool success;
  final int statusCode;
  final String message;

  const ChangePasswordResponseModel({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordResponseModelToJson(this);

  ChangePasswordEntity toEntity() {
    return ChangePasswordEntity(
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
