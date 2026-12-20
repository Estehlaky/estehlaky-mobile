import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_data_model.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';

part 'two_factor_response_model.g.dart';

@JsonSerializable()
class TwoFactorResponseModel {
  final LoginDataModel? data;
  final bool success;
  final int statusCode;
  final String message;

  const TwoFactorResponseModel({
    this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory TwoFactorResponseModel.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$TwoFactorResponseModelToJson(this);

  LoginResponseEntity toEntity() {
    return LoginResponseEntity(
      data: data?.toEntity(),
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
