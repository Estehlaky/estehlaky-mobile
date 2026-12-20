import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';

class DevicesState extends Equatable {
  final BaseState<List<DeviceSessionEntity>> sessions;
  final BaseState<SessionActionEntity> deleteSession;

  const DevicesState({required this.sessions, required this.deleteSession});

  factory DevicesState.initial() {
    return DevicesState(
      sessions: BaseState<List<DeviceSessionEntity>>.initial(),
      deleteSession: BaseState<SessionActionEntity>.initial(),
    );
  }

  DevicesState copyWith({
    BaseState<List<DeviceSessionEntity>>? sessions,
    BaseState<SessionActionEntity>? deleteSession,
  }) {
    return DevicesState(
      sessions: sessions ?? this.sessions,
      deleteSession: deleteSession ?? this.deleteSession,
    );
  }

  @override
  List<Object?> get props => [sessions, deleteSession];
}
