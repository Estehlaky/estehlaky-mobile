import 'package:json_annotation/json_annotation.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_user_entity.dart';

part 'login_user_model.g.dart';

@JsonSerializable()
class LoginUserModel {
  @JsonKey(fromJson: _idFromJson)
  final String id;

  final String? email;
  final String? phone;
  final String? fullName;

  @JsonKey(fromJson: _languageFromJson)
  final String preferredLanguage;

  @JsonKey(fromJson: _themeFromJson)
  final String theme;

  const LoginUserModel({
    required this.id,
    this.email,
    this.phone,
    this.fullName,
    required this.preferredLanguage,
    required this.theme,
  });

  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginUserModelToJson(this);

  static String _idFromJson(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return value;
    }
    throw FormatException('User ID is missing or invalid');
  }

  static String _languageFromJson(dynamic value) {
    return value?.toString() ?? 'ar';
  }

  static String _themeFromJson(dynamic value) {
    return value?.toString() ?? 'System';
  }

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
