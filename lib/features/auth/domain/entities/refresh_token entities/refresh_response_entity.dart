import 'package:equatable/equatable.dart';

import 'refresh_data_entity.dart';

class RefreshResponseEntity extends Equatable {
  final RefreshDataEntity? data;
  final bool success;
  final int statusCode;
  final String message;

  const RefreshResponseEntity({
    this.data,
    required this.success,
    required this.statusCode,
    required this.message,
  });

  @override
  List<Object?> get props => [data, success, statusCode, message];
}
