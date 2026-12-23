import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_user_entity.dart';

part 'register_user_model.g.dart';

@JsonSerializable()
class RegisterUserModel {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String? preferredLanguage;
  final String? theme;

  const RegisterUserModel({
    required this.id,
    required this.email,
    this.phone,
    required this.fullName,
    this.preferredLanguage,
    this.theme,
  });

  factory RegisterUserModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterUserModelToJson(this);

  RegisterUserEntity toEntity() {
    return RegisterUserEntity(
      id: id,
      email: email,
      phone: phone ?? '',
      fullName: fullName,
      preferredLanguage: preferredLanguage ?? 'ar',
      theme: theme ?? 'System',
    );
  }
}
