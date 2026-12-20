import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:estehlaky/features/settings/domain/use_cases/verify_email_use_case.dart';

import 'verify_email_use_case_test.mocks.dart';

@GenerateMocks([SettingsRepository])
class FakeRequestEmailConfirmationEntity extends Fake
    implements RequestEmailConfirmationEntity {}

class FakeVerifyEmailRequestEntity extends Fake
    implements VerifyEmailRequestEntity {}

void main() {
  late MockSettingsRepository repository;
  late VerifyEmailUseCase useCase;
  provideDummy<BaseResponse<RequestEmailConfirmationEntity>>(
    ErrorResponse<RequestEmailConfirmationEntity>('Dummy'),
  );
  setUp(() {
    repository = MockSettingsRepository();
    useCase = VerifyEmailUseCase(repository);
  });

  group('VerifyEmailUseCase', () {
    test('should call repository.verifyEmail with correct request', () async {
      final request = FakeVerifyEmailRequestEntity();
      final entity = FakeRequestEmailConfirmationEntity();
      final response = SuccessResponse<RequestEmailConfirmationEntity>(entity);

      when(repository.verifyEmail(request)).thenAnswer((_) async => response);

      final result = await useCase(request);

      expect(result, same(response));

      verify(repository.verifyEmail(request)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('should propagate repository exception', () async {
      final request = FakeVerifyEmailRequestEntity();

      when(repository.verifyEmail(request))
          .thenThrow(Exception('Verification failed'));

      expect(() => useCase(request), throwsA(isA<Exception>()));

      verify(repository.verifyEmail(request)).called(1);
    });
  });
}
