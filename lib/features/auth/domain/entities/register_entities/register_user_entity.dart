import 'package:equatable/equatable.dart';

class RegisterUserEntity extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const RegisterUserEntity({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.preferredLanguage,
    required this.theme,
  });

  @override
  List<Object?> get props => [
    id,
    email,
    phone,
    fullName,
    preferredLanguage,
    theme,
  ];
}
