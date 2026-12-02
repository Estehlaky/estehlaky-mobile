import 'package:equatable/equatable.dart';

class LoginRequestEntity extends Equatable {
  final String? email;
  final String? phone;
  final String password;
  final String? deviceId;

  const LoginRequestEntity({
    required this.email,
    this.phone,
    required this.password,
    this.deviceId,
  });

  @override
  List<Object?> get props => [email, phone, password, deviceId];
}
