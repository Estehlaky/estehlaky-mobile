import 'package:equatable/equatable.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_data_entity.dart';

class RegisterResponseEntity extends Equatable {
  final RegisterDataEntity? data;
  final bool success;
  final int statusCode;
  final String message;

  const RegisterResponseEntity({
    required this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [data, success, statusCode, message];
}
