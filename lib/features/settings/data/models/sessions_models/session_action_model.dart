import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'session_action_model.g.dart';

@JsonSerializable()
class SessionActionModel {
  final bool success;
  final int statusCode;
  final String message;

  const SessionActionModel({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory SessionActionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionActionModelFromJson(json);

  Map<String, dynamic> toJson() => _$SessionActionModelToJson(this);

  SessionActionEntity toEntity() {
    return SessionActionEntity(
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
