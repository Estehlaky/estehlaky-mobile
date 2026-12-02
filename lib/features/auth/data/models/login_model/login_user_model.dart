import 'package:estehlaky/features/auth/domain/entities/login_entities/login_user_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_user_model.g.dart';

@JsonSerializable()
class LoginUserModel {
  final String id;
  final String email;
  final String phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const LoginUserModel({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.preferredLanguage,
    required this.theme,
  });

  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginUserModelToJson(this);

  LoginUserEntity toEntity() {
    return LoginUserEntity(
      id: id,
      email: email,
      phone: phone,
      fullName: fullName,
      preferredLanguage: preferredLanguage,
      theme: theme,
    );
  }
}
