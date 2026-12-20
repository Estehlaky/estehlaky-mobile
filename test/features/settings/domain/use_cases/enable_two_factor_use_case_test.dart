import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';
import 'package:estehlaky/features/settings/domain/use_cases/enable_two_factor_use_case.dart';

import 'enable_two_factor_use_case_test.mocks.dart';

@GenerateMocks([SettingsRepository])
class FakeTwoFactorActionEntity extends Fake implements TwoFactorActionEntity {}

void main() {
  late MockSettingsRepository repository;
  late EnableTwoFactorUseCase useCase;
  provideDummy<BaseResponse<TwoFactorActionEntity>>(
    ErrorResponse<TwoFactorActionEntity>('Dummy'),
  );
  setUp(() {
    repository = MockSettingsRepository();
    useCase = EnableTwoFactorUseCase(repository);
  });

  group('EnableTwoFactorUseCase', () {
    test(
      'should call repository.enableTwoFactor and return response',
      () async {
        final entity = FakeTwoFactorActionEntity();
        final response = SuccessResponse<TwoFactorActionEntity>(entity);

        when(repository.enableTwoFactor()).thenAnswer((_) async => response);

        final result = await useCase();

        expect(result, same(response));

        verify(repository.enableTwoFactor()).called(1);
        verifyNoMoreInteractions(repository);
      },
    );

    test('should propagate repository exception', () async {
      when(repository.enableTwoFactor()).thenThrow(Exception('Enable failed'));

      expect(() => useCase(), throwsA(isA<Exception>()));

      verify(repository.enableTwoFactor()).called(1);
    });
  });
}
