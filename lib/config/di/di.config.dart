// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cookie_jar/cookie_jar.dart' as _i557;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:uuid/uuid.dart' as _i706;

import '../../features/auth/data/client/auth_api_client.dart' as _i347;
import '../../features/auth/data/client/auth_refresh_api_client.dart' as _i109;
import '../../features/auth/data/data_sources/contract/remote/auth_remote_data_source.dart'
    as _i9;
import '../../features/auth/data/data_sources/impl/remote/auth_remote_data_source_impl.dart'
    as _i42;
import '../../features/auth/data/repositories/auth_repositories_impl.dart'
    as _i394;
import '../../features/auth/domain/repositories/auth_repositories.dart'
    as _i962;
import '../../features/auth/domain/use_cases/forget_password_usecase.dart'
    as _i27;
import '../../features/auth/domain/use_cases/login_use_case.dart' as _i1038;
import '../../features/auth/domain/use_cases/register_use_case.dart' as _i1010;
import '../../features/auth/domain/use_cases/reset_password_usecase.dart'
    as _i348;
import '../../features/auth/domain/use_cases/verify_two_factor_use_case.dart'
    as _i814;
import '../../features/auth/presentation/forget_password/cubit/forget_password_view_model.dart'
    as _i535;
import '../../features/auth/presentation/login/cubit/login_cubit.dart' as _i179;
import '../../features/auth/presentation/login/cubit/two_factor_cubit.dart'
    as _i953;
import '../../features/auth/presentation/sign_up/cubit/register_cubit.dart'
    as _i726;
import '../../features/profile/data/client/profile_api_client.dart' as _i881;
import '../../features/profile/data/data_sources/contract/remote/profile_remote_data_source.dart'
    as _i28;
import '../../features/profile/data/data_sources/impl/remote/profile_remote_data_source_impl.dart'
    as _i23;
import '../../features/profile/data/repositories/profile_repository_impl.dart'
    as _i334;
import '../../features/profile/domain/repositories/profile_repository.dart'
    as _i894;
import '../../features/profile/domain/use_cases/change_password_use_case.dart'
    as _i266;
import '../../features/profile/domain/use_cases/get_profile_use_case.dart'
    as _i110;
import '../../features/profile/domain/use_cases/update_profile_use_case.dart'
    as _i186;
import '../../features/profile/presentation/cubit/profile_cubit.dart' as _i36;
import '../../features/settings/data/client/devices_api_service.dart' as _i187;
import '../../features/settings/data/client/settings_api_client.dart' as _i840;
import '../../features/settings/data/data_sources/contract/remote/devices_remote_data_source.dart'
    as _i620;
import '../../features/settings/data/data_sources/contract/remote/settings_remote_data_source.dart'
    as _i358;
import '../../features/settings/data/data_sources/impl/remote/devices_remote_data_source_impl.dart'
    as _i538;
import '../../features/settings/data/data_sources/impl/remote/settings_remote_data_source_impl.dart'
    as _i1028;
import '../../features/settings/data/repositories/devices_repository_impl.dart'
    as _i241;
import '../../features/settings/data/repositories/settings_repositories_impl.dart'
    as _i850;
import '../../features/settings/domain/repositories/devices_repository.dart'
    as _i841;
import '../../features/settings/domain/repositories/settings_repositories.dart'
    as _i635;
import '../../features/settings/domain/use_cases/delete_session_use_case.dart'
    as _i126;
import '../../features/settings/domain/use_cases/disable_two_factor_use_case.dart'
    as _i548;
import '../../features/settings/domain/use_cases/enable_two_factor_use_case.dart'
    as _i10;
import '../../features/settings/domain/use_cases/get_sessions_use_case.dart'
    as _i202;
import '../../features/settings/domain/use_cases/logout_use_case.dart' as _i725;
import '../../features/settings/domain/use_cases/request_email_confirmation_use_case.dart'
    as _i335;
import '../../features/settings/domain/use_cases/verify_email_use_case.dart'
    as _i565;
import '../../features/settings/presentation/cubit/devices_cubit.dart' as _i196;
import '../../features/settings/presentation/cubit/settings_cubit.dart'
    as _i792;
import '../../features/splash/repositories/onboarding_repository.dart' as _i973;
import '../../features/splash/repositories/onboarding_repository_impl.dart'
    as _i772;
import '../../features/splash/usecases/complete_onboarding_use_case.dart'
    as _i822;
import '../../features/splash/usecases/has_seen_onboarding_use_case.dart'
    as _i897;
import '../device_id/device_id_services.dart' as _i560;
import '../device_id/uuid.dart' as _i54;
import '../dio/auth_interceptor.dart' as _i839;
import '../dio/cookie_jar_module.dart' as _i661;
import '../dio/dio_module.dart' as _i977;
import '../session/session_invalidation_notifier.dart' as _i243;
import '../session/session_invalidation_notifier_impl.dart' as _i574;
import '../session/session_service.dart' as _i105;
import '../storage/secure_storage_service.dart' as _i666;
import '../storage/settings_storage_service.dart' as _i431;
import 'di.dart' as _i913;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    final storageModule = _$StorageModule();
    final cookieJarModule = _$CookieJarModule();
    final dioModule = _$DioModule();
    gh.lazySingleton<_i706.Uuid>(() => appModule.uuid);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => storageModule.provideFlutterSecureStorage(),
    );
    await gh.lazySingletonAsync<_i557.CookieJar>(
      () => cookieJarModule.cookieJar,
      preResolve: true,
    );
    gh.lazySingleton<_i431.SettingsStorageService>(
      () => _i431.SettingsStorageService(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => dioModule.refreshDio(gh<_i557.CookieJar>()),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i54.UuidGenerator>(() => const _i54.UuidGeneratorImpl());
    gh.lazySingleton<_i973.OnboardingRepository>(
      () => _i772.OnboardingRepositoryImpl(gh<_i431.SettingsStorageService>()),
    );
    gh.lazySingleton<_i243.SessionInvalidationNotifier>(
      () => _i574.SessionInvalidationNotifierImpl(),
    );
    gh.lazySingleton<_i560.DeviceIdService>(
      () => _i560.DeviceIdService(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i54.UuidGenerator>(),
      ),
    );
    gh.lazySingleton<_i666.SecureStorageService>(
      () => _i666.SecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i105.SessionService>(
      () => _i105.SessionService(gh<_i666.SecureStorageService>()),
    );
    gh.singleton<_i109.AuthRefreshApiClient>(
      () =>
          _i109.AuthRefreshApiClient(gh<_i361.Dio>(instanceName: 'refreshDio')),
    );
    gh.lazySingleton<_i822.CompleteOnboardingUseCase>(
      () => _i822.CompleteOnboardingUseCase(gh<_i973.OnboardingRepository>()),
    );
    gh.lazySingleton<_i897.HasSeenOnboardingUseCase>(
      () => _i897.HasSeenOnboardingUseCase(gh<_i973.OnboardingRepository>()),
    );
    gh.lazySingleton<_i839.AuthInterceptor>(
      () => _i839.AuthInterceptor(
        gh<_i105.SessionService>(),
        gh<_i243.SessionInvalidationNotifier>(),
        gh<_i560.DeviceIdService>(),
        gh<_i557.CookieJar>(),
        gh<_i361.Dio>(instanceName: 'refreshDio'),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => dioModule.dio(gh<_i839.AuthInterceptor>(), gh<_i557.CookieJar>()),
    );
    gh.singleton<_i347.AuthApiClient>(
      () => _i347.AuthApiClient(gh<_i361.Dio>()),
    );
    gh.singleton<_i881.ProfileApiClient>(
      () => _i881.ProfileApiClient(gh<_i361.Dio>()),
    );
    gh.singleton<_i187.DevicesApiService>(
      () => _i187.DevicesApiService(gh<_i361.Dio>()),
    );
    gh.singleton<_i840.SettingsApiClient>(
      () => _i840.SettingsApiClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i28.ProfileRemoteDataSource>(
      () => _i23.ProfileRemoteDataSourceImpl(gh<_i881.ProfileApiClient>()),
    );
    gh.factory<_i620.DevicesRemoteDataSource>(
      () => _i538.DevicesRemoteDataSourceImpl(gh<_i187.DevicesApiService>()),
    );
    gh.lazySingleton<_i894.ProfileRepository>(
      () => _i334.ProfileRepositoryImpl(gh<_i28.ProfileRemoteDataSource>()),
    );
    gh.factory<_i358.SettingsRemoteDataSource>(
      () => _i1028.SettingsRemoteDataSourceImpl(gh<_i840.SettingsApiClient>()),
    );
    gh.factory<_i9.AuthRemoteDataSource>(
      () => _i42.AuthRemoteDataSourceImpl(
        apiClient: gh<_i347.AuthApiClient>(),
        refreshApiClient: gh<_i109.AuthRefreshApiClient>(),
        cookieJar: gh<_i557.CookieJar>(),
      ),
    );
    gh.factory<_i962.AuthRepositories>(
      () => _i394.AuthRepositoryImpl(
        gh<_i9.AuthRemoteDataSource>(),
        gh<_i105.SessionService>(),
        gh<_i560.DeviceIdService>(),
      ),
    );
    gh.factory<_i635.SettingsRepository>(
      () => _i850.SettingsRepositoryImpl(gh<_i358.SettingsRemoteDataSource>()),
    );
    gh.factory<_i548.DisableTwoFactorUseCase>(
      () => _i548.DisableTwoFactorUseCase(gh<_i635.SettingsRepository>()),
    );
    gh.factory<_i10.EnableTwoFactorUseCase>(
      () => _i10.EnableTwoFactorUseCase(gh<_i635.SettingsRepository>()),
    );
    gh.factory<_i335.RequestEmailConfirmationUseCase>(
      () =>
          _i335.RequestEmailConfirmationUseCase(gh<_i635.SettingsRepository>()),
    );
    gh.factory<_i565.VerifyEmailUseCase>(
      () => _i565.VerifyEmailUseCase(gh<_i635.SettingsRepository>()),
    );
    gh.lazySingleton<_i725.LogoutUseCase>(
      () => _i725.LogoutUseCase(gh<_i635.SettingsRepository>()),
    );
    gh.factory<_i1038.LoginUseCase>(
      () => _i1038.LoginUseCase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i1010.RegisterUseCase>(
      () => _i1010.RegisterUseCase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i814.VerifyTwoFactorUseCase>(
      () => _i814.VerifyTwoFactorUseCase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i726.RegisterCubit>(
      () => _i726.RegisterCubit(gh<_i1010.RegisterUseCase>()),
    );
    gh.factory<_i841.DevicesRepository>(
      () => _i241.DevicesRepositoryImpl(gh<_i620.DevicesRemoteDataSource>()),
    );
    gh.factory<_i179.LoginCubit>(
      () => _i179.LoginCubit(
        gh<_i1038.LoginUseCase>(),
        gh<_i814.VerifyTwoFactorUseCase>(),
      ),
    );
    gh.factory<_i27.ForgetPasswordUseCase>(
      () => _i27.ForgetPasswordUseCase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i348.ResetPasswordUseCase>(
      () => _i348.ResetPasswordUseCase(gh<_i962.AuthRepositories>()),
    );
    gh.factory<_i953.TwoFactorCubit>(
      () => _i953.TwoFactorCubit(gh<_i814.VerifyTwoFactorUseCase>()),
    );
    gh.factory<_i126.DeleteSessionUseCase>(
      () => _i126.DeleteSessionUseCase(gh<_i841.DevicesRepository>()),
    );
    gh.factory<_i202.GetSessionsUseCase>(
      () => _i202.GetSessionsUseCase(gh<_i841.DevicesRepository>()),
    );
    gh.lazySingleton<_i266.ChangePasswordUseCase>(
      () => _i266.ChangePasswordUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.lazySingleton<_i110.GetProfileUseCase>(
      () => _i110.GetProfileUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.lazySingleton<_i186.UpdateProfileUseCase>(
      () => _i186.UpdateProfileUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i196.DevicesCubit>(
      () => _i196.DevicesCubit(
        gh<_i202.GetSessionsUseCase>(),
        gh<_i126.DeleteSessionUseCase>(),
      ),
    );
    gh.factory<_i792.SettingsCubit>(
      () => _i792.SettingsCubit(
        gh<_i335.RequestEmailConfirmationUseCase>(),
        gh<_i565.VerifyEmailUseCase>(),
        gh<_i10.EnableTwoFactorUseCase>(),
        gh<_i548.DisableTwoFactorUseCase>(),
        gh<_i105.SessionService>(),
        gh<_i725.LogoutUseCase>(),
      ),
    );
    gh.factory<_i36.ProfileCubit>(
      () => _i36.ProfileCubit(
        gh<_i110.GetProfileUseCase>(),
        gh<_i186.UpdateProfileUseCase>(),
        gh<_i266.ChangePasswordUseCase>(),
      ),
    );
    gh.factory<_i535.ForgetPasswordViewModel>(
      () => _i535.ForgetPasswordViewModel(
        gh<_i27.ForgetPasswordUseCase>(),
        gh<_i348.ResetPasswordUseCase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i54.AppModule {}

class _$StorageModule extends _i913.StorageModule {}

class _$CookieJarModule extends _i661.CookieJarModule {}

class _$DioModule extends _i977.DioModule {}
