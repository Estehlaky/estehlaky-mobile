import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';
import 'package:estehlaky/features/settings/domain/use_cases/delete_session_use_case.dart';
import 'package:estehlaky/features/settings/domain/use_cases/get_sessions_use_case.dart';
import 'package:estehlaky/features/settings/presentation/cubit/devices_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'devices_cubit_test.mocks.dart';

@GenerateMocks([GetSessionsUseCase, DeleteSessionUseCase])
class FakeDeviceSession extends Fake implements DeviceSessionEntity {
  @override
  final String id;

  FakeDeviceSession(this.id);
}

class FakeSessionsResponse extends Fake implements SessionsResponseEntity {
  @override
  final bool success;

  @override
  final List<DeviceSessionEntity> sessions;

  FakeSessionsResponse({required this.success, required this.sessions});
}

class FakeSessionAction extends Fake implements SessionActionEntity {
  @override
  final bool success;

  FakeSessionAction({required this.success});
}

void main() {
  provideDummy<BaseResponse<SessionsResponseEntity>>(
    ErrorResponse<SessionsResponseEntity>('Dummy'),
  );

  provideDummy<BaseResponse<SessionActionEntity>>(
    ErrorResponse<SessionActionEntity>('Dummy'),
  );

  late MockGetSessionsUseCase getSessionsUseCase;
  late MockDeleteSessionUseCase deleteSessionUseCase;
  late DevicesCubit cubit;

  setUp(() {
    getSessionsUseCase = MockGetSessionsUseCase();
    deleteSessionUseCase = MockDeleteSessionUseCase();

    cubit = DevicesCubit(getSessionsUseCase, deleteSessionUseCase);
  });

  tearDown(() async {
    await cubit.close();
  });

  final session1 = FakeDeviceSession('session-1');
  final session2 = FakeDeviceSession('session-2');

  final sessionsResponse = FakeSessionsResponse(
    success: true,
    sessions: [session1, session2],
  );

  final successfulAction = FakeSessionAction(success: true);

  group('getSessions', () {
    test('emits loading then success', () async {
      when(getSessionsUseCase()).thenAnswer(
        (_) async => SuccessResponse<SessionsResponseEntity>(sessionsResponse),
      );

      final states = <bool>[];

      final subscription = cubit.stream.listen((state) {
        states.add(state.sessions.isLoading);
      });

      await cubit.getSessions();

      // Wait for pending stream events.
      await Future<void>.delayed(Duration.zero);

      expect(states, [true, false]);
      expect(cubit.state.sessions.data, [session1, session2]);
      expect(cubit.state.sessions.errorMessage, isNull);

      await subscription.cancel();

      verify(getSessionsUseCase()).called(1);
    });

    test('emits error when use case returns ErrorResponse', () async {
      when(getSessionsUseCase()).thenAnswer(
        (_) async =>
            ErrorResponse<SessionsResponseEntity>('Failed to load sessions'),
      );

      await cubit.getSessions();

      expect(cubit.state.sessions.isLoading, false);
      expect(cubit.state.sessions.errorMessage, 'Failed to load sessions');
      expect(cubit.state.sessions.data, isNull);
    });

    test('emits error when response data is null', () async {
      when(
        getSessionsUseCase(),
      ).thenAnswer((_) async => SuccessResponse<SessionsResponseEntity>(null));

      await cubit.getSessions();

      expect(cubit.state.sessions.errorMessage, 'Failed to load sessions.');
    });

    test('emits error when response success is false', () async {
      when(getSessionsUseCase()).thenAnswer(
        (_) async => SuccessResponse<SessionsResponseEntity>(
          FakeSessionsResponse(success: false, sessions: []),
        ),
      );

      await cubit.getSessions();

      expect(cubit.state.sessions.errorMessage, 'Failed to load sessions.');
    });

    test('emits error when use case throws exception', () async {
      when(getSessionsUseCase()).thenThrow(Exception('Network error'));

      await cubit.getSessions();

      expect(cubit.state.sessions.errorMessage, contains('Network error'));
    });
  });

  group('deleteSession', () {
    test('deletes session and updates sessions list', () async {
      when(getSessionsUseCase()).thenAnswer(
        (_) async => SuccessResponse<SessionsResponseEntity>(sessionsResponse),
      );

      when(deleteSessionUseCase('session-1')).thenAnswer(
        (_) async => SuccessResponse<SessionActionEntity>(successfulAction),
      );

      await cubit.getSessions();
      await cubit.deleteSession('session-1');

      expect(cubit.state.sessions.data, [session2]);
      expect(cubit.state.deleteSession.data, successfulAction);
      expect(cubit.state.deleteSession.errorMessage, isNull);

      verify(deleteSessionUseCase('session-1')).called(1);
    });

    test('emits error when delete returns ErrorResponse', () async {
      when(deleteSessionUseCase('session-1')).thenAnswer(
        (_) async =>
            ErrorResponse<SessionActionEntity>('Failed to delete session'),
      );

      await cubit.deleteSession('session-1');

      expect(
        cubit.state.deleteSession.errorMessage,
        'Failed to delete session',
      );
      expect(cubit.state.deleteSession.data, isNull);
    });

    test('emits error when delete response data is null', () async {
      when(deleteSessionUseCase('session-1'))
          .thenAnswer((_) async => SuccessResponse<SessionActionEntity>(null));

      await cubit.deleteSession('session-1');

      expect(
        cubit.state.deleteSession.errorMessage,
        'Failed to delete session.',
      );
    });

    test('emits error when delete response success is false', () async {
      when(deleteSessionUseCase('session-1')).thenAnswer(
        (_) async => SuccessResponse<SessionActionEntity>(
          FakeSessionAction(success: false),
        ),
      );

      await cubit.deleteSession('session-1');

      expect(
        cubit.state.deleteSession.errorMessage,
        'Failed to delete session.',
      );
    });

    test('emits error when delete use case throws exception', () async {
      when(deleteSessionUseCase('session-1'))
          .thenThrow(Exception('Delete failed'));

      await cubit.deleteSession('session-1');

      expect(cubit.state.deleteSession.errorMessage, contains('Delete failed'));
    });
  });

  group('resetDeleteSessionState', () {
    test('resets delete state to initial', () async {
      when(deleteSessionUseCase('session-1')).thenAnswer(
        (_) async => SuccessResponse<SessionActionEntity>(successfulAction),
      );

      await cubit.deleteSession('session-1');

      cubit.resetDeleteSessionState();

      expect(cubit.state.deleteSession.isLoading, false);
      expect(cubit.state.deleteSession.data, isNull);
      expect(cubit.state.deleteSession.errorMessage, isNull);
    });
  });
}
