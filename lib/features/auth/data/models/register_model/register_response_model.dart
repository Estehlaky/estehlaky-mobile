import 'package:estehlaky/features/auth/data/models/register_model/register_data_model.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'register_response_model.g.dart';

@JsonSerializable()
class RegisterResponseModel {
  final RegisterDataModel? data;
  final bool success;
  final int statusCode;
  final String message;

  const RegisterResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterResponseModelToJson(this);

  RegisterResponseEntity toEntity() {
    return RegisterResponseEntity(
      data: data?.toEntity(),
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
