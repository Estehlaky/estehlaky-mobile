import 'package:equatable/equatable.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_data_entity.dart';

class LoginResponseEntity extends Equatable {
  final LoginDataEntity? data;
  final bool success;
  final int statusCode;
  final String message;

  const LoginResponseEntity({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [data, success, statusCode, message];
}
