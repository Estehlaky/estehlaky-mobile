import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_profile_response_model.g.dart';

@JsonSerializable()
class GetProfileResponseModel {
  final GetProfileDataModel data;
  final bool success;
  final int statusCode;
  final String message;

  const GetProfileResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory GetProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      _$GetProfileResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetProfileResponseModelToJson(this);

  GetProfileEntity toEntity() => data.toEntity();
}

@JsonSerializable()
class GetProfileDataModel {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const GetProfileDataModel({
    required this.id,
    required this.email,
    this.phone,
    required this.fullName,
    required this.preferredLanguage,
    required this.theme,
  });

  factory GetProfileDataModel.fromJson(Map<String, dynamic> json) =>
      _$GetProfileDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetProfileDataModelToJson(this);

  GetProfileEntity toEntity() {
    return GetProfileEntity(
      id: id,
      email: email,
      phone: phone,
      fullName: fullName,
      preferredLanguage: preferredLanguage,
      theme: theme,
    );
  }
}
