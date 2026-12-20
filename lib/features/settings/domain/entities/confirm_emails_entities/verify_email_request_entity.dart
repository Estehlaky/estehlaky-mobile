import 'package:equatable/equatable.dart';

class VerifyEmailRequestEntity extends Equatable {
  final String otp;

  const VerifyEmailRequestEntity({required this.otp});

  @override
  List<Object?> get props => [otp];
}
