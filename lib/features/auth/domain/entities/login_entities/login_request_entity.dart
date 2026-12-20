import 'package:equatable/equatable.dart';

class LoginRequestEntity extends Equatable {
  final String? email;
  final String? phone;
  final String password;

  const LoginRequestEntity({this.email, this.phone, required this.password});

  @override
  List<Object?> get props => [email, phone, password];
}
