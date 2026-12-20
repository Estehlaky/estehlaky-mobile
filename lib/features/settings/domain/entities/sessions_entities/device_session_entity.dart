import 'package:equatable/equatable.dart';

class DeviceSessionEntity extends Equatable {
  final String id;
  final String? deviceId;
  final String? ipAddress;
  final String? userAgent;
  final DateTime startedAt;
  final DateTime lastActiveAt;
  final DateTime expiresAt;

  const DeviceSessionEntity({
    required this.id,
    this.deviceId,
    this.ipAddress,
    this.userAgent,
    required this.startedAt,
    required this.lastActiveAt,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [
    id,
    deviceId,
    ipAddress,
    userAgent,
    startedAt,
    lastActiveAt,
    expiresAt,
  ];
}
