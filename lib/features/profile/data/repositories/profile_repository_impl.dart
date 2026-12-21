import 'package:estehlaky/config/api_error_handler/api_error_handler.dart';
import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/features/profile/data/data_sources/contract/remote/profile_remote_data_source.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/repositories/profile_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  @override
  Future<BaseResponse<GetProfileEntity>> getProfile() async {
    try {
      final response = await _remoteDataSource.getProfile();
      final profileEntity = response.toEntity();

      return SuccessResponse<GetProfileEntity>(profileEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<GetProfileEntity>(e);
    }
  }

  @override
  Future<BaseResponse<UpdateProfileEntity>> updateProfile(
    UpdateProfileRequestModel request,
  ) async {
    try {
      final response = await _remoteDataSource.updateProfile(request);
      final profileEntity = response.toEntity();

      return SuccessResponse<UpdateProfileEntity>(profileEntity);
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<UpdateProfileEntity>(e);
    }
  }

  @override
  Future<BaseResponse<ChangePasswordEntity>> changePassword(
    ChangePasswordRequestModel request,
  ) async {
    try {
      final response = await _remoteDataSource.changePassword(request);

      return SuccessResponse<ChangePasswordEntity>(response.toEntity());
    } on Exception catch (e) {
      return ApiErrorHandler.handleException<ChangePasswordEntity>(e);
    }
  }
}
