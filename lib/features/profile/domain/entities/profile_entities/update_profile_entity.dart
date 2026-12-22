import 'package:equatable/equatable.dart';

class UpdateProfileEntity extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const UpdateProfileEntity({
    required this.id,
    required this.email,
    this.phone,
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
