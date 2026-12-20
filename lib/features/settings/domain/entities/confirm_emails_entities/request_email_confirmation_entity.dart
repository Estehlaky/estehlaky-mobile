import 'package:equatable/equatable.dart';

class RequestEmailConfirmationEntity extends Equatable {
  final bool success;
  final int statusCode;
  final String message;

  const RequestEmailConfirmationEntity({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [success, statusCode, message];
}
