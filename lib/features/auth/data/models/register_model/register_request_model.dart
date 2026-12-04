import 'package:json_annotation/json_annotation.dart';

part 'register_request_model.g.dart';

@JsonSerializable()
class RegisterRequestModel {
  final String email;
  final String password;
  final String phone;
  final String fullName;
  final String language;
  final String? deviceId;

  const RegisterRequestModel({
    required this.email,
    required this.password,
    required this.phone,
    required this.fullName,
    required this.language,
    this.deviceId,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}
