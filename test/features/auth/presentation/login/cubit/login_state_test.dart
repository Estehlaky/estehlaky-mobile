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

  group('LoginState Tests', () {
    test('initial should initialize login and verification correctly', () {
      // Arrange & Act
      final state = LoginState.initial();

      // Assert
      expect(state.login.isLoading, isFalse);
      expect(state.login.errorMessage, isNull);
      expect(state.login.data, isNull);

      expect(state.verification.isLoading, isFalse);
      expect(state.verification.errorMessage, isNull);
      expect(state.verification.data, isNull);
    });

    test('constructor should initialize both properties correctly', () {
      // Arrange
      final login = BaseState<LoginResponseEntity>.success(loginResponse);
      final verification = BaseState<LoginResponseEntity>.loading();

      // Act
      final state = LoginState(login: login, verification: verification);

      // Assert
      expect(state.login, equals(login));
      expect(state.verification, equals(verification));
    });

    test('copyWith should update login state', () {
      // Arrange
      final initialState = LoginState.initial();
      final newLogin = BaseState<LoginResponseEntity>.success(loginResponse);

      // Act
      final updatedState = initialState.copyWith(login: newLogin);

      // Assert
      expect(updatedState.login, equals(newLogin));
      expect(updatedState.verification, equals(initialState.verification));
    });

    test('copyWith should update verification state', () {
      // Arrange
      final initialState = LoginState.initial();
      final newVerification = BaseState<LoginResponseEntity>.success(
        loginResponse,
      );

      // Act
      final updatedState = initialState.copyWith(verification: newVerification);

      // Assert
      expect(updatedState.verification, equals(newVerification));
      expect(updatedState.login, equals(initialState.login));
    });

    test('copyWith should update both login and verification states', () {
      // Arrange
      final newLogin = BaseState<LoginResponseEntity>.success(loginResponse);
      final newVerification = BaseState<LoginResponseEntity>.error(
        'Verification failed',
      );

      // Act
      final updatedState = LoginState.initial().copyWith(
        login: newLogin,
        verification: newVerification,
      );

      // Assert
      expect(updatedState.login, equals(newLogin));
      expect(updatedState.verification, equals(newVerification));
    });

    test('copyWith should preserve old values when arguments are null', () {
      // Arrange
      final login = BaseState<LoginResponseEntity>.success(loginResponse);
      final verification = BaseState<LoginResponseEntity>.error(
        'Verification failed',
      );

      final state = LoginState(login: login, verification: verification);

      // Act
      final updatedState = state.copyWith();

      // Assert
      expect(updatedState.login, equals(login));
      expect(updatedState.verification, equals(verification));
    });

    test('two states with the same values should be equal', () {
      // Arrange
      final login = BaseState<LoginResponseEntity>.success(loginResponse);
      final verification = BaseState<LoginResponseEntity>.initial();

      final state1 = LoginState(login: login, verification: verification);

      final state2 = LoginState(login: login, verification: verification);

      // Assert
      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
    });

    test('states with different login values should not be equal', () {
      // Arrange
      final state1 = LoginState.initial().copyWith(
        login: BaseState<LoginResponseEntity>.success(loginResponse),
      );

      final state2 = LoginState.initial().copyWith(
        login: BaseState<LoginResponseEntity>.error('Login failed'),
      );

      // Assert
      expect(state1, isNot(equals(state2)));
    });

    test('states with different verification values should not be equal', () {
      // Arrange
      final state1 = LoginState.initial().copyWith(
        verification: BaseState<LoginResponseEntity>.success(loginResponse),
      );

      final state2 = LoginState.initial().copyWith(
        verification: BaseState<LoginResponseEntity>.error(
          'Verification failed',
        ),
      );

      // Assert
      expect(state1, isNot(equals(state2)));
    });

    test('props should contain login and verification', () {
      // Arrange
      final login = BaseState<LoginResponseEntity>.initial();
      final verification = BaseState<LoginResponseEntity>.loading();

      final state = LoginState(login: login, verification: verification);

      // Assert
      expect(state.props, [login, verification]);
    });
  });
}
