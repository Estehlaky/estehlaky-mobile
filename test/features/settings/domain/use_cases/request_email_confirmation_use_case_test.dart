import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:estehlaky/features/settings/domain/use_cases/request_email_confirmation_use_case.dart';

import 'request_email_confirmation_use_case_test.mocks.dart';

@GenerateMocks([SettingsRepository])
class FakeRequestEmailConfirmationEntity extends Fake
    implements RequestEmailConfirmationEntity {}

void main() {
  late MockSettingsRepository repository;
  late RequestEmailConfirmationUseCase useCase;
  provideDummy<BaseResponse<RequestEmailConfirmationEntity>>(
    ErrorResponse<RequestEmailConfirmationEntity>('Dummy'),
  );
  setUp(() {
    repository = MockSettingsRepository();
    useCase = RequestEmailConfirmationUseCase(repository);
  });

  group('RequestEmailConfirmationUseCase', () {
    test('should call repository and return response', () async {
      final entity = FakeRequestEmailConfirmationEntity();
      final response = SuccessResponse<RequestEmailConfirmationEntity>(entity);

      when(repository.requestEmailConfirmation())
          .thenAnswer((_) async => response);

      final result = await useCase();

      expect(result, same(response));

      verify(repository.requestEmailConfirmation()).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('should propagate repository exception', () async {
      when(repository.requestEmailConfirmation())
          .thenThrow(Exception('Request failed'));

      expect(() => useCase(), throwsA(isA<Exception>()));

      verify(repository.requestEmailConfirmation()).called(1);
    });
  });
}
