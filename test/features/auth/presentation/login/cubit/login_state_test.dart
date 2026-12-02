import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LoginResponseEntity loginResponse;

  setUp(() {
    loginResponse = const LoginResponseEntity(
      data: null,
      success: true,
      statusCode: 200,
      message: 'Login successful',
    );
  });

  group('LoginState', () {
    test('should create initial state correctly', () {
      final state = LoginState.initial();

      expect(state.login.isLoading, false);
      expect(state.login.errorMessage, null);
      expect(state.login.data, null);
    });

    test('should create state with required login value', () {
      final login = BaseState<LoginResponseEntity>.success(loginResponse);

      final state = LoginState(login: login);

      expect(state.login, login);
      expect(state.login.data, loginResponse);
    });

    test('copyWith should update login state', () {
      final initialState = LoginState.initial();

      final newLogin = BaseState<LoginResponseEntity>.success(loginResponse);

      final updatedState = initialState.copyWith(login: newLogin);

      expect(updatedState.login, newLogin);
      expect(updatedState.login.data, loginResponse);
    });

    test('copyWith should keep the old login when login is null', () {
      final originalLogin = BaseState<LoginResponseEntity>.success(
        loginResponse,
      );

      final state = LoginState(login: originalLogin);

      final updatedState = state.copyWith();

      expect(updatedState.login, originalLogin);
      expect(updatedState.login.data, loginResponse);
    });

    test('should support Equatable comparison', () {
      final login = BaseState<LoginResponseEntity>.success(loginResponse);

      final state1 = LoginState(login: login);
      final state2 = LoginState(login: login);

      expect(state1, equals(state2));
    });

    test('should have different states when login values differ', () {
      final successState = LoginState(
        login: BaseState<LoginResponseEntity>.success(loginResponse),
      );

      final errorState = LoginState(
        login: BaseState<LoginResponseEntity>.error('Login failed'),
      );

      expect(successState, isNot(equals(errorState)));
    });

    test('props should contain login', () {
      final login = BaseState<LoginResponseEntity>.initial();

      final state = LoginState(login: login);

      expect(state.props, [login]);
    });
  });
}
