import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:json_annotation/json_annotation.dart';

import 'login_data_model.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginResponseModel {
  final LoginDataModel? data;
  final bool success;
  final int statusCode;
  final String message;

  const LoginResponseModel({
    this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseModelToJson(this);

  LoginResponseEntity toEntity() {
    return LoginResponseEntity(
      data: data?.toEntity(),
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
