import 'package:equatable/equatable.dart';

import 'login_data_entity.dart';

class LoginResponseEntity extends Equatable {
  final LoginDataEntity? data;
  final bool success;
  final int statusCode;
  final String message;

  const LoginResponseEntity({
    this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [data, success, statusCode, message];
}
