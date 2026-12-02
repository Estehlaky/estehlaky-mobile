import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';

class LoginState extends Equatable {
  final BaseState<LoginResponseEntity> login;

  const LoginState({required this.login});

  LoginState.initial() : this(login: BaseState<LoginResponseEntity>.initial());

  LoginState copyWith({
    BaseState<LoginResponseEntity>? login,
    bool? rememberMe,
  }) {
    return LoginState(login: login ?? this.login);
  }

  @override
  List<Object?> get props => [login];
}
