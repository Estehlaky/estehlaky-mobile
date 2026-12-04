import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const registerResponse = RegisterResponseEntity(
    data: null,
    success: true,
    statusCode: 201,
    message: 'Registration successful',
  );

  group('RegisterState', () {
    test('creates an initial state', () {
      final state = RegisterState.initial();

      expect(state.register.isLoading, isFalse);
      expect(state.register.errorMessage, isNull);
      expect(state.register.data, isNull);
    });

    test('copyWith updates the registration state', () {
      final register = BaseState<RegisterResponseEntity>.success(
        registerResponse,
      );

      final updatedState = RegisterState.initial().copyWith(register: register);

      expect(updatedState.register, register);
      expect(updatedState.register.data, registerResponse);
    });

    test('copyWith keeps the existing registration state when omitted', () {
      final register = BaseState<RegisterResponseEntity>.error(
        'Email is taken',
      );
      final state = RegisterState(register: register);

      expect(state.copyWith().register, register);
    });

    test('compares states by registration value', () {
      final successState = RegisterState(
        register: BaseState<RegisterResponseEntity>.success(registerResponse),
      );
      final equalState = RegisterState(
        register: BaseState<RegisterResponseEntity>.success(registerResponse),
      );
      final errorState = RegisterState(
        register: BaseState<RegisterResponseEntity>.error(
          'Registration failed',
        ),
      );

      expect(successState, equals(equalState));
      expect(successState, isNot(equals(errorState)));
      expect(successState.props, [successState.register]);
    });
  });
}
