import 'package:estehlaky/features/auth/domain/entities/refresh_token%20entities/refresh_response_entity.dart';
import 'package:json_annotation/json_annotation.dart';

import 'refresh_data_model.dart';

part 'refresh_response_model.g.dart';

@JsonSerializable()
class RefreshResponseModel {
  final RefreshDataModel? data;
  final bool success;
  final int statusCode;
  final String message;

  const RefreshResponseModel({
    this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory RefreshResponseModel.fromJson(Map<String, dynamic> json) =>
      _$RefreshResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$RefreshResponseModelToJson(this);

  RefreshResponseEntity toEntity() {
    return RefreshResponseEntity(
      data: data?.toEntity(),
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
