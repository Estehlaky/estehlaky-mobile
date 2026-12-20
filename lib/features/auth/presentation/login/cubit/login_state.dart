import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';

class LoginState extends Equatable {
  final BaseState<LoginResponseEntity> login;
  final BaseState<LoginResponseEntity> verification;
  const LoginState({required this.login, required this.verification});

  LoginState.initial()
    : this(
        login: BaseState<LoginResponseEntity>.initial(),
        verification: BaseState<LoginResponseEntity>.initial(),
      );

  LoginState copyWith({
    BaseState<LoginResponseEntity>? login,
    BaseState<LoginResponseEntity>? verification,
  }) {
    return LoginState(
      login: login ?? this.login,
      verification: verification ?? this.verification,
    );
  }

  @override
  List<Object?> get props => [login, verification];
}
