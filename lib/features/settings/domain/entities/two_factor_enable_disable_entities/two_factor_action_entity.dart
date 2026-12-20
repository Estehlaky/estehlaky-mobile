import 'package:equatable/equatable.dart';

class TwoFactorActionEntity extends Equatable {
  final bool success;
  final int statusCode;
  final String message;

  const TwoFactorActionEntity({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [success, statusCode, message];
}
