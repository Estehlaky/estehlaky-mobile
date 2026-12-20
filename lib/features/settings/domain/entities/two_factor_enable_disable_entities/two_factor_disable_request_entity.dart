import 'package:equatable/equatable.dart';

class TwoFactorDisableRequestEntity extends Equatable {
  final String password;

  const TwoFactorDisableRequestEntity({required this.password});

  @override
  List<Object?> get props => [password];
}
