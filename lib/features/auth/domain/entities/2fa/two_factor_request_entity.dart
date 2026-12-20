import 'package:equatable/equatable.dart';

class TwoFactorRequestEntity extends Equatable {
  final String? email;
  final String? phone;
  final String twoFactorCode;
  final String challengeId;
  final String? deviceId;

  const TwoFactorRequestEntity({
    this.email,
    this.phone,
    required this.twoFactorCode,
    required this.challengeId,
    this.deviceId,
  });

  @override
  List<Object?> get props => [
    email,
    phone,
    twoFactorCode,
    challengeId,
    deviceId,
  ];
}
