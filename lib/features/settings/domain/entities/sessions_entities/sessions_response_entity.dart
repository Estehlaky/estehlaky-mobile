import 'package:equatable/equatable.dart';

import 'device_session_entity.dart';

class SessionsResponseEntity extends Equatable {
  final List<DeviceSessionEntity> sessions;
  final bool success;
  final int statusCode;
  final String message;

  const SessionsResponseEntity({
    required this.sessions,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [sessions, success, statusCode, message];
}
