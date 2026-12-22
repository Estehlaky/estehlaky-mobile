import 'package:json_annotation/json_annotation.dart';

part 'update_profile_request_model.g.dart';

@JsonSerializable()
class UpdateProfileRequestModel {
  final String fullName;
  final String phoneNumber;
  final String? profilePictureUrl;
  final String language;
  final String? deviceId;

  const UpdateProfileRequestModel({
    required this.fullName,
    required this.phoneNumber,
    this.profilePictureUrl,
    required this.language,
    this.deviceId,
  });

  factory UpdateProfileRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileRequestModelToJson(this);
}
