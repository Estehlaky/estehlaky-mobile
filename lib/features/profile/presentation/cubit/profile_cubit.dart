import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/use_cases/change_password_use_case.dart';
import 'package:estehlaky/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:estehlaky/features/profile/domain/use_cases/update_profile_use_case.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;

  ProfileCubit(
    this._getProfileUseCase,
    this._updateProfileUseCase,
    this._changePasswordUseCase,
  ) : super(ProfileState.initial());

  // Get Profile
  Future<void> getProfile() async {
    emit(state.copyWith(getProfile: BaseState.loading()));

    try {
      final response = await _getProfileUseCase();

      switch (response) {
        case SuccessResponse<GetProfileEntity>():
          final profile = response.data;

          if (profile != null) {
            emit(state.copyWith(getProfile: BaseState.success(profile)));
          } else {
            emit(
              state.copyWith(
                getProfile: BaseState.error('Profile data is empty'),
              ),
            );
          }

        case ErrorResponse<GetProfileEntity>():
          emit(
            state.copyWith(getProfile: BaseState.error(response.errorMessage)),
          );
      }
    } catch (e) {
      emit(state.copyWith(getProfile: BaseState.error(e.toString())));
    }
  }

  // Update Profile
  Future<void> updateProfile(UpdateProfileRequestModel request) async {
    emit(state.copyWith(updateProfile: BaseState.loading()));

    try {
      final response = await _updateProfileUseCase(request);

      switch (response) {
        case SuccessResponse<UpdateProfileEntity>():
          final profile = response.data;

          if (profile != null) {
            emit(state.copyWith(updateProfile: BaseState.success(profile)));
          } else {
            emit(
              state.copyWith(
                updateProfile: BaseState.error('Profile data is empty'),
              ),
            );
          }

        case ErrorResponse<UpdateProfileEntity>():
          emit(
            state.copyWith(
              updateProfile: BaseState.error(response.errorMessage),
            ),
          );
      }
    } catch (e) {
      emit(state.copyWith(updateProfile: BaseState.error(e.toString())));
    }
  }

  // Change Password
  Future<void> changePassword(ChangePasswordRequestModel request) async {
    emit(state.copyWith(changePassword: BaseState.loading()));

    try {
      final response = await _changePasswordUseCase(request);

      switch (response) {
        case SuccessResponse<ChangePasswordEntity>():
          final result = response.data;

          if (result != null) {
            emit(state.copyWith(changePassword: BaseState.success(result)));
          } else {
            emit(
              state.copyWith(
                changePassword: BaseState.error(
                  'Change password data is empty',
                ),
              ),
            );
          }

        case ErrorResponse<ChangePasswordEntity>():
          emit(
            state.copyWith(
              changePassword: BaseState.error(response.errorMessage),
            ),
          );
      }
    } catch (e) {
      emit(state.copyWith(changePassword: BaseState.error(e.toString())));
    }
  }

  // Reset States
  void resetGetProfileState() {
    emit(state.copyWith(getProfile: BaseState<GetProfileEntity>.initial()));
  }

  void resetUpdateProfileState() {
    emit(
      state.copyWith(updateProfile: BaseState<UpdateProfileEntity>.initial()),
    );
  }

  void resetChangePasswordState() {
    emit(
      state.copyWith(changePassword: BaseState<ChangePasswordEntity>.initial()),
    );
  }
}
