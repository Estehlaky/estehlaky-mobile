import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/session_action_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/devices_repository.dart';
import 'package:estehlaky/features/settings/domain/use_cases/delete_session_use_case.dart';

import 'delete_session_use_case_test.mocks.dart';

@GenerateMocks([DevicesRepository])
class FakeSessionActionEntity extends Fake implements SessionActionEntity {}

void main() {
  late MockDevicesRepository repository;
  late DeleteSessionUseCase useCase;
  provideDummy<BaseResponse<SessionActionEntity>>(
    ErrorResponse<SessionActionEntity>('Dummy'),
  );
  setUp(() {
    repository = MockDevicesRepository();
    useCase = DeleteSessionUseCase(repository);
  });

  group('DeleteSessionUseCase', () {
    const sessionId = 'session-123';

    test('should call repository.deleteSession with correct ID', () async {
      final entity = FakeSessionActionEntity();
      final response = SuccessResponse<SessionActionEntity>(entity);

      when(repository.deleteSession(sessionId))
          .thenAnswer((_) async => response);

      final result = await useCase(sessionId);

      expect(result, same(response));
      verify(repository.deleteSession(sessionId)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('should propagate repository exception', () async {
      when(repository.deleteSession(sessionId))
          .thenThrow(Exception('Delete failed'));

      expect(() => useCase(sessionId), throwsA(isA<Exception>()));

      verify(repository.deleteSession(sessionId)).called(1);
    });
  });
}
