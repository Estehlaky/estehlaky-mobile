import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:estehlaky/features/settings/domain/use_cases/disable_two_factor_use_case.dart';

import 'disable_two_factor_use_case_test.mocks.dart';

@GenerateMocks([SettingsRepository])
class FakeTwoFactorActionEntity extends Fake implements TwoFactorActionEntity {}

class FakeTwoFactorDisableRequestEntity extends Fake
    implements TwoFactorDisableRequestEntity {}

void main() {
  late MockSettingsRepository repository;
  late DisableTwoFactorUseCase useCase;
  provideDummy<BaseResponse<TwoFactorActionEntity>>(
    ErrorResponse<TwoFactorActionEntity>('Dummy'),
  );
  setUp(() {
    repository = MockSettingsRepository();
    useCase = DisableTwoFactorUseCase(repository);
  });

  group('DisableTwoFactorUseCase', () {
    test(
      'should call repository.disableTwoFactor with correct request',
      () async {
        final request = FakeTwoFactorDisableRequestEntity();
        final entity = FakeTwoFactorActionEntity();
        final response = SuccessResponse<TwoFactorActionEntity>(entity);

        when(repository.disableTwoFactor(request))
            .thenAnswer((_) async => response);

        final result = await useCase(request);

        expect(result, same(response));

        verify(repository.disableTwoFactor(request)).called(1);
        verifyNoMoreInteractions(repository);
      },
    );

    test('should propagate repository exception', () async {
      final request = FakeTwoFactorDisableRequestEntity();

      when(repository.disableTwoFactor(request))
          .thenThrow(Exception('Disable failed'));

      expect(() => useCase(request), throwsA(isA<Exception>()));

      verify(repository.disableTwoFactor(request)).called(1);
    });
  });
}
