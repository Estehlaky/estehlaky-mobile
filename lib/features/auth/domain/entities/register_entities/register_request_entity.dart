import 'package:equatable/equatable.dart';

class RegisterRequestEntity extends Equatable {
  final String email;
  final String password;
  final String phone;
  final String fullName;
  final String language;
  final String? deviceId;

  const RegisterRequestEntity({
    required this.email,
    required this.password,
    required this.phone,
    required this.fullName,
    required this.language,
    this.deviceId,
  });

  @override
  List<Object?> get props => [
    email,
    password,
    phone,
    fullName,
    language,
    deviceId,
  ];
}
