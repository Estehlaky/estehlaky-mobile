import 'package:json_annotation/json_annotation.dart';

part 'login_request_model.g.dart';

@JsonSerializable()
class LoginRequestModel {
  final String? email;
  final String? phone;
  final String password;
  final String? deviceId;

  const LoginRequestModel({
    required this.email,
    this.phone,
    required this.password,
    this.deviceId,
  });

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginRequestModelToJson(this);
}
