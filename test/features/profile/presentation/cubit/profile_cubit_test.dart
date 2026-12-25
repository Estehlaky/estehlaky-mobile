import 'package:bloc_test/bloc_test.dart';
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
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'profile_cubit_test.mocks.dart';

@GenerateMocks([GetProfileUseCase, UpdateProfileUseCase, ChangePasswordUseCase])
void main() {
  provideDummy<BaseResponse<GetProfileEntity>>(
    ErrorResponse<GetProfileEntity>('Dummy error'),
  );
  provideDummy<BaseResponse<UpdateProfileEntity>>(
    ErrorResponse<UpdateProfileEntity>('Dummy error'),
  );
  provideDummy<BaseResponse<ChangePasswordEntity>>(
    ErrorResponse<ChangePasswordEntity>('Dummy error'),
  );

  late MockGetProfileUseCase mockGetProfileUseCase;
  late MockUpdateProfileUseCase mockUpdateProfileUseCase;
  late MockChangePasswordUseCase mockChangePasswordUseCase;

  late ProfileCubit cubit;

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

  const updateRequest = UpdateProfileRequestModel(
    fullName: 'Hesham Mohamed',
    phoneNumber: '01012345678',
    profilePictureUrl: null,
    language: 'ar',
    deviceId: 'device-123',
  );

  const changePasswordRequest = ChangePasswordRequestModel(
    currentPassword: 'OldPassword123!',
    newPassword: 'NewPassword123!',
  );

  setUp(() {
    mockGetProfileUseCase = MockGetProfileUseCase();
    mockUpdateProfileUseCase = MockUpdateProfileUseCase();
    mockChangePasswordUseCase = MockChangePasswordUseCase();

    cubit = ProfileCubit(
      mockGetProfileUseCase,
      mockUpdateProfileUseCase,
      mockChangePasswordUseCase,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('ProfileCubit - Initial State', () {
    test('should have initial state', () {
      expect(cubit.state, ProfileState.initial());
    });
  });

  // ---------------------------------------------------------------------------
  // Get Profile
  // ---------------------------------------------------------------------------

  group('getProfile', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits loading and success when profile is retrieved successfully',
      build: () {
        when(mockGetProfileUseCase()).thenAnswer(
          (_) async => SuccessResponse<GetProfileEntity>(getProfileEntity),
        );
        return cubit;
      },
      act: (cubit) => cubit.getProfile(),
      expect: () => [
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(getProfileEntity),
        ),
      ],
      verify: (_) {
        verify(mockGetProfileUseCase()).called(1);
        verifyNoMoreInteractions(mockGetProfileUseCase);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits loading and error when API returns an error',
      build: () {
        when(mockGetProfileUseCase()).thenAnswer(
          (_) async => ErrorResponse<GetProfileEntity>('Failed to get profile'),
        );
        return cubit;
      },
      act: (cubit) => cubit.getProfile(),
      expect: () => [
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.error(
            'Failed to get profile',
          ),
        ),
      ],
      verify: (_) {
        verify(mockGetProfileUseCase()).called(1);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when profile data is empty',
      build: () {
        when(mockGetProfileUseCase())
            .thenAnswer((_) async => SuccessResponse<GetProfileEntity>(null));
        return cubit;
      },
      act: (cubit) => cubit.getProfile(),
      expect: () => [
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.error(
            'Profile data is empty',
          ),
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when an unexpected exception occurs',
      build: () {
        when(mockGetProfileUseCase()).thenThrow(Exception('Network error'));
        return cubit;
      },
      act: (cubit) => cubit.getProfile(),
      expect: () => [
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.error(
            'Exception: Network error',
          ),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // Update Profile
  // ---------------------------------------------------------------------------

  group('updateProfile', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits loading and success when profile is updated successfully',
      build: () {
        when(mockUpdateProfileUseCase(updateRequest)).thenAnswer(
          (_) async =>
              SuccessResponse<UpdateProfileEntity>(updateProfileEntity),
        );
        return cubit;
      },
      act: (cubit) => cubit.updateProfile(updateRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.success(
            updateProfileEntity,
          ),
        ),
      ],
      verify: (_) {
        verify(mockUpdateProfileUseCase(updateRequest)).called(1);
        verifyNoMoreInteractions(mockUpdateProfileUseCase);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits loading and error when API returns an error',
      build: () {
        when(mockUpdateProfileUseCase(updateRequest)).thenAnswer(
          (_) async =>
              ErrorResponse<UpdateProfileEntity>('Failed to update profile'),
        );
        return cubit;
      },
      act: (cubit) => cubit.updateProfile(updateRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.error(
            'Failed to update profile',
          ),
        ),
      ],
      verify: (_) {
        verify(mockUpdateProfileUseCase(updateRequest)).called(1);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when updated profile data is empty',
      build: () {
        when(
          mockUpdateProfileUseCase(updateRequest),
        ).thenAnswer((_) async => SuccessResponse<UpdateProfileEntity>(null));
        return cubit;
      },
      act: (cubit) => cubit.updateProfile(updateRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.error(
            'Profile data is empty',
          ),
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when an unexpected exception occurs',
      build: () {
        when(mockUpdateProfileUseCase(updateRequest))
            .thenThrow(Exception('Network error'));
        return cubit;
      },
      act: (cubit) => cubit.updateProfile(updateRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.error(
            'Exception: Network error',
          ),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // Change Password
  // ---------------------------------------------------------------------------

  group('changePassword', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits loading and success when password is changed successfully',
      build: () {
        when(mockChangePasswordUseCase(changePasswordRequest)).thenAnswer(
          (_) async =>
              SuccessResponse<ChangePasswordEntity>(changePasswordEntity),
        );
        return cubit;
      },
      act: (cubit) => cubit.changePassword(changePasswordRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.success(
            changePasswordEntity,
          ),
        ),
      ],
      verify: (_) {
        verify(mockChangePasswordUseCase(changePasswordRequest)).called(1);
        verifyNoMoreInteractions(mockChangePasswordUseCase);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits loading and error when API returns an error',
      build: () {
        when(mockChangePasswordUseCase(changePasswordRequest)).thenAnswer(
          (_) async =>
              ErrorResponse<ChangePasswordEntity>('Failed to change password'),
        );
        return cubit;
      },
      act: (cubit) => cubit.changePassword(changePasswordRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.error(
            'Failed to change password',
          ),
        ),
      ],
      verify: (_) {
        verify(mockChangePasswordUseCase(changePasswordRequest)).called(1);
      },
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when change password data is empty',
      build: () {
        when(
          mockChangePasswordUseCase(changePasswordRequest),
        ).thenAnswer((_) async => SuccessResponse<ChangePasswordEntity>(null));
        return cubit;
      },
      act: (cubit) => cubit.changePassword(changePasswordRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.error(
            'Change password data is empty',
          ),
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits error when an unexpected exception occurs',
      build: () {
        when(mockChangePasswordUseCase(changePasswordRequest))
            .thenThrow(Exception('Network error'));
        return cubit;
      },
      act: (cubit) => cubit.changePassword(changePasswordRequest),
      expect: () => [
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.error(
            'Exception: Network error',
          ),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // Reset States
  // ---------------------------------------------------------------------------

  group('Reset States', () {
    blocTest<ProfileCubit, ProfileState>(
      'resets get profile state',
      build: () {
        when(mockGetProfileUseCase()).thenAnswer(
          (_) async => SuccessResponse<GetProfileEntity>(getProfileEntity),
        );
        return cubit;
      },
      act: (cubit) async {
        await cubit.getProfile();
        cubit.resetGetProfileState();
      },
      expect: () => [
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(getProfileEntity),
        ),
        ProfileState.initial(),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'resets update profile state',
      build: () {
        when(mockUpdateProfileUseCase(updateRequest)).thenAnswer(
          (_) async =>
              SuccessResponse<UpdateProfileEntity>(updateProfileEntity),
        );
        return cubit;
      },
      act: (cubit) async {
        await cubit.updateProfile(updateRequest);
        cubit.resetUpdateProfileState();
      },
      expect: () => [
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          updateProfile: BaseState<UpdateProfileEntity>.success(
            updateProfileEntity,
          ),
        ),
        ProfileState.initial(),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'resets change password state',
      build: () {
        when(mockChangePasswordUseCase(changePasswordRequest)).thenAnswer(
          (_) async =>
              SuccessResponse<ChangePasswordEntity>(changePasswordEntity),
        );
        return cubit;
      },
      act: (cubit) async {
        await cubit.changePassword(changePasswordRequest);
        cubit.resetChangePasswordState();
      },
      expect: () => [
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.loading(),
        ),
        ProfileState.initial().copyWith(
          changePassword: BaseState<ChangePasswordEntity>.success(
            changePasswordEntity,
          ),
        ),
        ProfileState.initial(),
      ],
    );
  });
}
