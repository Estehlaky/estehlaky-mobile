import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_profile_response_model.g.dart';

@JsonSerializable()
class UpdateProfileResponseModel {
  final UpdateProfileDataModel data;
  final bool success;
  final int statusCode;
  final String message;

  const UpdateProfileResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory UpdateProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileResponseModelToJson(this);

  UpdateProfileEntity toEntity() => data.toEntity();
}

@JsonSerializable()
class UpdateProfileDataModel {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const UpdateProfileDataModel({
    required this.id,
    required this.email,
    this.phone,
    required this.fullName,
    required this.preferredLanguage,
    required this.theme,
  });

  factory UpdateProfileDataModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileDataModelToJson(this);

  UpdateProfileEntity toEntity() {
    return UpdateProfileEntity(
      id: id,
      email: email,
      phone: phone,
      fullName: fullName,
      preferredLanguage: preferredLanguage,
      theme: theme,
    );
  }
}
