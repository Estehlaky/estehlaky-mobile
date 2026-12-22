import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';

import 'package:estehlaky/features/settings/data/data_sources/contract/remote/settings_remote_data_source.dart';
import 'package:estehlaky/features/settings/data/models/confirm_email_models/verify_email_request_model.dart';
import 'package:estehlaky/features/settings/data/models/two_factor_enable_disable_model/two_factor_disable_request_model.dart';

import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/request_email_confirmation_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/confirm_emails_entities/verify_email_request_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_action_entity.dart';
import 'package:estehlaky/features/settings/domain/entities/two_factor_enable_disable_entities/two_factor_disable_request_entity.dart';
import 'package:estehlaky/features/settings/domain/repositories/settings_repositories.dart';

import 'package:injectable/injectable.dart';

@Injectable(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsRemoteDataSource _remoteDataSource;

  SettingsRepositoryImpl(this._remoteDataSource);

  @override
  Future<BaseResponse<RequestEmailConfirmationEntity>>
  requestEmailConfirmation() async {
    try {
      final response = await _remoteDataSource.requestEmailConfirmation();

      return SuccessResponse<RequestEmailConfirmationEntity>(
        response.toEntity(),
      );
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  @override
  Future<BaseResponse<RequestEmailConfirmationEntity>> verifyEmail(
    VerifyEmailRequestEntity request,
  ) async {
    try {
      final response = await _remoteDataSource.verifyEmail(
        VerifyEmailRequestModel(otp: request.otp),
      );

      return SuccessResponse<RequestEmailConfirmationEntity>(
        response.toEntity(),
      );
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  // ==================== TWO FACTOR AUTHENTICATION ====================

  @override
  Future<BaseResponse<TwoFactorActionEntity>> enableTwoFactor() async {
    try {
      final response = await _remoteDataSource.enableTwoFactor();

      if (!response.success) {
        return ErrorResponse<TwoFactorActionEntity>(response.message);
      }

      return SuccessResponse<TwoFactorActionEntity>(response.toEntity());
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  @override
  Future<BaseResponse<TwoFactorActionEntity>> disableTwoFactor(
    TwoFactorDisableRequestEntity request,
  ) async {
    try {
      final requestModel = TwoFactorDisableRequestModel.fromEntity(request);

      final response = await _remoteDataSource.disableTwoFactor(requestModel);

      if (!response.success) {
        return ErrorResponse<TwoFactorActionEntity>(response.message);
      }

      return SuccessResponse<TwoFactorActionEntity>(response.toEntity());
    } on Exception catch (e) {
      return ApiErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
  }
}
