import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_session_model.g.dart';

@JsonSerializable()
class DeviceSessionModel {
  final String id;
  final String? deviceId;
  final String? ipAddress;
  final String? userAgent;
  final DateTime startedAt;
  final DateTime lastActiveAt;
  final DateTime expiresAt;

  const DeviceSessionModel({
    required this.id,
    this.deviceId,
    this.ipAddress,
    this.userAgent,
    required this.startedAt,
    required this.lastActiveAt,
    required this.expiresAt,
  });

  factory DeviceSessionModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceSessionModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceSessionModelToJson(this);

  DeviceSessionEntity toEntity() {
    return DeviceSessionEntity(
      id: id,
      deviceId: deviceId,
      ipAddress: ipAddress,
      userAgent: userAgent,
      startedAt: startedAt,
      lastActiveAt: lastActiveAt,
      expiresAt: expiresAt,
    );
  }
}
