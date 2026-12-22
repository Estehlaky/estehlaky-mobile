import 'package:equatable/equatable.dart';

class GetProfileEntity extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final String fullName;
  final String preferredLanguage;
  final String theme;

  const GetProfileEntity({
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
