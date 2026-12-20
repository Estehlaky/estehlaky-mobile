import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/sessions_response_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/devices_repository.dart';
import 'package:estehlaky/features/settings/domain/use_cases/get_sessions_use_case.dart';

import 'get_sessions_use_case_test.mocks.dart';

@GenerateMocks([DevicesRepository])
class FakeSessionsResponseEntity extends Fake
    implements SessionsResponseEntity {}

void main() {
  late MockDevicesRepository repository;
  late GetSessionsUseCase useCase;
  provideDummy<BaseResponse<SessionsResponseEntity>>(
    ErrorResponse<SessionsResponseEntity>('Dummy'),
  );
  setUp(() {
    repository = MockDevicesRepository();
    useCase = GetSessionsUseCase(repository);
  });

  group('GetSessionsUseCase', () {
    test('should call repository.getSessions and return response', () async {
      final entity = FakeSessionsResponseEntity();
      final response = SuccessResponse<SessionsResponseEntity>(entity);

      when(repository.getSessions()).thenAnswer((_) async => response);

      final result = await useCase();

      expect(result, same(response));

      verify(repository.getSessions()).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('should propagate repository exception', () async {
      when(repository.getSessions())
          .thenThrow(Exception('Get sessions failed'));

      expect(() => useCase(), throwsA(isA<Exception>()));

      verify(repository.getSessions()).called(1);
    });
  });
}
