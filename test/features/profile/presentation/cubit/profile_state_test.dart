import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const getProfileEntity = GetProfileEntity(
    id: 'user-123',
    email: 'hesham@example.com',
    phone: '01012345678',
    fullName: 'Hesham Mohamed',
    preferredLanguage: 'ar',
    theme: 'System',
  );

  const updateProfileEntity = UpdateProfileEntity(
    id: 'user-123',
    email: 'hesham@example.com',
    phone: '01012345678',
    fullName: 'Hesham Mohamed',
    preferredLanguage: 'ar',
    theme: 'System',
  );

  const changePasswordEntity = ChangePasswordEntity(
    success: true,
    statusCode: 200,
    message: 'Password changed successfully',
  );

  group('ProfileState', () {
    group('initial', () {
      test('should return initial state for all fields', () {
        final state = ProfileState.initial();

        expect(state.getProfile.isLoading, false);
        expect(state.getProfile.errorMessage, isNull);
        expect(state.getProfile.data, isNull);

        expect(state.updateProfile.isLoading, false);
        expect(state.updateProfile.errorMessage, isNull);
        expect(state.updateProfile.data, isNull);

        expect(state.changePassword.isLoading, false);
        expect(state.changePassword.errorMessage, isNull);
        expect(state.changePassword.data, isNull);
      });
    });

    group('copyWith', () {
      test('should update getProfile only', () {
        final state = ProfileState.initial();

        final result = state.copyWith(
          getProfile: BaseState<GetProfileEntity>.success(getProfileEntity),
        );

        expect(result.getProfile.data, getProfileEntity);
        expect(result.updateProfile, state.updateProfile);
        expect(result.changePassword, state.changePassword);
      });

      test('should update updateProfile only', () {
        final state = ProfileState.initial();

        final result = state.copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.success(
            updateProfileEntity,
          ),
        );

        expect(result.updateProfile.data, updateProfileEntity);
        expect(result.getProfile, state.getProfile);
        expect(result.changePassword, state.changePassword);
      });

      test('should update changePassword only', () {
        final state = ProfileState.initial();

        final result = state.copyWith(
          changePassword: BaseState<ChangePasswordEntity>.success(
            changePasswordEntity,
          ),
        );

        expect(result.changePassword.data, changePasswordEntity);
        expect(result.getProfile, state.getProfile);
        expect(result.updateProfile, state.updateProfile);
      });

      test('should update all fields', () {
        final state = ProfileState.initial();

        final result = state.copyWith(
          getProfile: BaseState<GetProfileEntity>.success(getProfileEntity),
          updateProfile: BaseState<UpdateProfileEntity>.success(
            updateProfileEntity,
          ),
          changePassword: BaseState<ChangePasswordEntity>.success(
            changePasswordEntity,
          ),
        );

        expect(result.getProfile.data, getProfileEntity);
        expect(result.updateProfile.data, updateProfileEntity);
        expect(result.changePassword.data, changePasswordEntity);
      });

      test('should keep old values when no parameters are provided', () {
        final state = ProfileState.initial();

        final result = state.copyWith();

        expect(result, state);
      });
    });

    group('Equatable', () {
      test('should consider two identical states equal', () {
        final state1 = ProfileState.initial();
        final state2 = ProfileState.initial();

        expect(state1, equals(state2));
      });

      test('should consider states with different values unequal', () {
        final state1 = ProfileState.initial();

        final state2 = state1.copyWith(
          getProfile: BaseState<GetProfileEntity>.success(getProfileEntity),
        );

        expect(state1, isNot(equals(state2)));
      });

      test('should return correct props', () {
        final state = ProfileState.initial();

        expect(state.props, [
          state.getProfile,
          state.updateProfile,
          state.changePassword,
        ]);
      });
    });
  });
}
