import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';

class TwoFactorState extends Equatable {
  final BaseState<LoginResponseEntity> verification;

  const TwoFactorState({required this.verification});

  factory TwoFactorState.initial() {
    return TwoFactorState(
      verification: BaseState<LoginResponseEntity>.initial(),
    );
  }

  TwoFactorState copyWith({BaseState<LoginResponseEntity>? verification}) {
    return TwoFactorState(verification: verification ?? this.verification);
  }

  @override
  List<Object?> get props => [verification];
}
