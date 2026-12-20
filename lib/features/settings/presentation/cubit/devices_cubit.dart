import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/use_cases/delete_session_use_case.dart';
import 'package:estehlaky/features/settings/domain/use_cases/get_sessions_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';

import 'devices_state.dart';

@injectable
class DevicesCubit extends Cubit<DevicesState> {
  final GetSessionsUseCase _getSessionsUseCase;
  final DeleteSessionUseCase _deleteSessionUseCase;

  DevicesCubit(this._getSessionsUseCase, this._deleteSessionUseCase)
    : super(DevicesState.initial());

  // Get all active sessions
  Future<void> getSessions() async {
    emit(
      state.copyWith(sessions: BaseState<List<DeviceSessionEntity>>.loading()),
    );

    try {
      final result = await _getSessionsUseCase();

      switch (result) {
        case SuccessResponse():
          final data = result.data;

          if (data == null || !data.success) {
            emit(
              state.copyWith(
                sessions: BaseState<List<DeviceSessionEntity>>.error(
                  'Failed to load sessions.',
                ),
              ),
            );
            return;
          }

          emit(
            state.copyWith(
              sessions: BaseState<List<DeviceSessionEntity>>.success(
                data.sessions,
              ),
            ),
          );

        case ErrorResponse():
          emit(
            state.copyWith(
              sessions: BaseState<List<DeviceSessionEntity>>.error(
                result.errorMessage,
              ),
            ),
          );
      }
    } catch (e) {
      emit(
        state.copyWith(
          sessions: BaseState<List<DeviceSessionEntity>>.error(e.toString()),
        ),
      );
    }
  }

  // Delete a specific session
  Future<void> deleteSession(String id) async {
    emit(
      state.copyWith(deleteSession: BaseState<SessionActionEntity>.loading()),
    );

    try {
      final result = await _deleteSessionUseCase(id);

      switch (result) {
        case SuccessResponse():
          final data = result.data;

          if (data == null || !data.success) {
            emit(
              state.copyWith(
                deleteSession: BaseState<SessionActionEntity>.error(
                  'Failed to delete session.',
                ),
              ),
            );
            return;
          }

          // Remove the deleted session from the current list.
          final updatedSessions =
              state.sessions.data
                  ?.where((session) => session.id != id)
                  .toList() ??
              [];

          emit(
            state.copyWith(
              sessions: BaseState<List<DeviceSessionEntity>>.success(
                updatedSessions,
              ),
              deleteSession: BaseState<SessionActionEntity>.success(data),
            ),
          );

        case ErrorResponse():
          emit(
            state.copyWith(
              deleteSession: BaseState<SessionActionEntity>.error(
                result.errorMessage,
              ),
            ),
          );
      }
    } catch (e) {
      emit(
        state.copyWith(
          deleteSession: BaseState<SessionActionEntity>.error(e.toString()),
        ),
      );
    }
  }

  // Reset delete state after showing the result
  void resetDeleteSessionState() {
    emit(
      state.copyWith(deleteSession: BaseState<SessionActionEntity>.initial()),
    );
  }
}
