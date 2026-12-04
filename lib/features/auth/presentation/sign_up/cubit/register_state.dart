import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';

class RegisterState extends Equatable {
  final BaseState<RegisterResponseEntity> register;

  const RegisterState({required this.register});

  factory RegisterState.initial() {
    return RegisterState(register: BaseState<RegisterResponseEntity>.initial());
  }

  RegisterState copyWith({BaseState<RegisterResponseEntity>? register}) {
    return RegisterState(register: register ?? this.register);
  }

  @override
  List<Object?> get props => [register];
}
