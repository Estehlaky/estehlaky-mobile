import 'package:equatable/equatable.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';

class ProfileState extends Equatable {
  final BaseState<GetProfileEntity> getProfile;
  final BaseState<UpdateProfileEntity> updateProfile;
  final BaseState<ChangePasswordEntity> changePassword;

  const ProfileState({
    required this.getProfile,
    required this.updateProfile,
    required this.changePassword,
  });

  factory ProfileState.initial() {
    return ProfileState(
      getProfile: BaseState<GetProfileEntity>.initial(),
      updateProfile: BaseState<UpdateProfileEntity>.initial(),
      changePassword: BaseState<ChangePasswordEntity>.initial(),
    );
  }

  ProfileState copyWith({
    BaseState<GetProfileEntity>? getProfile,
    BaseState<UpdateProfileEntity>? updateProfile,
    BaseState<ChangePasswordEntity>? changePassword,
  }) {
    return ProfileState(
      getProfile: getProfile ?? this.getProfile,
      updateProfile: updateProfile ?? this.updateProfile,
      changePassword: changePassword ?? this.changePassword,
    );
  }

  @override
  List<Object?> get props => [getProfile, updateProfile, changePassword];
}
