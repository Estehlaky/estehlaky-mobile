import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/presentation/cubit/devices_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class FakeDeviceSession extends Fake implements DeviceSessionEntity {}

class FakeSessionAction extends Fake implements SessionActionEntity {}

void main() {
  group('DevicesState', () {
    test('initial creates state with initial values', () {
      final state = DevicesState.initial();

      expect(state.sessions.isLoading, false);
      expect(state.sessions.data, isNull);
      expect(state.sessions.errorMessage, isNull);

      expect(state.deleteSession.isLoading, false);
      expect(state.deleteSession.data, isNull);
      expect(state.deleteSession.errorMessage, isNull);
    });

    test('copyWith updates sessions', () {
      final session = FakeDeviceSession();

      final state = DevicesState.initial().copyWith(
        sessions: BaseState<List<DeviceSessionEntity>>.success([session]),
      );

      expect(state.sessions.data, [session]);
      expect(state.deleteSession.data, isNull);
    });

    test('copyWith updates deleteSession', () {
      final action = FakeSessionAction();

      final state = DevicesState.initial().copyWith(
        deleteSession: BaseState<SessionActionEntity>.success(action),
      );

      expect(state.deleteSession.data, action);
      expect(state.sessions.data, isNull);
    });

    test('copyWith preserves existing values when arguments are null', () {
      final session = FakeDeviceSession();
      final action = FakeSessionAction();

      final original = DevicesState(
        sessions: BaseState<List<DeviceSessionEntity>>.success([session]),
        deleteSession: BaseState<SessionActionEntity>.success(action),
      );

      final updated = original.copyWith();

      expect(updated, original);
    });

    test('states with same values are equal', () {
      expect(DevicesState.initial(), DevicesState.initial());
    });
  });
}
