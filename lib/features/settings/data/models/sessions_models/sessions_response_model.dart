import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';
import 'package:json_annotation/json_annotation.dart';

import 'device_session_model.dart';

part 'sessions_response_model.g.dart';

@JsonSerializable()
class SessionsResponseModel {
  final List<DeviceSessionModel> data;
  final bool success;
  final int statusCode;
  final String message;

  const SessionsResponseModel({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory SessionsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SessionsResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$SessionsResponseModelToJson(this);

  SessionsResponseEntity toEntity() {
    return SessionsResponseEntity(
      sessions: data.map((session) => session.toEntity()).toList(),
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
