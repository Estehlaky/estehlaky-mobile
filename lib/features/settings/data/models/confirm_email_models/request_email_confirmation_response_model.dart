import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:json_annotation/json_annotation.dart';
part 'request_email_confirmation_response_model.g.dart';

@JsonSerializable()
class RequestEmailConfirmationResponseModel {
  final bool success;
  final int statusCode;
  final String message;

  RequestEmailConfirmationResponseModel({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory RequestEmailConfirmationResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => _$RequestEmailConfirmationResponseModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$RequestEmailConfirmationResponseModelToJson(this);

  RequestEmailConfirmationEntity toEntity() {
    return RequestEmailConfirmationEntity(
      success: success,
      statusCode: statusCode,
      message: message,
    );
  }
}
