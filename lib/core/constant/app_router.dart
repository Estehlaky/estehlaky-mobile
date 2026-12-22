import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/core/bottom_navigation/main_shell.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/create_new_password_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/reset_password_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/verify_otp_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/widgets/registration_success_view.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/two_factor_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/view/home_view.dart';
import 'package:estehlaky/features/auth/presentation/login/view/login_view.dart';
import 'package:estehlaky/features/auth/presentation/login/view/two_factor_view.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_cubit.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/view/signup_view.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/view/change_password_view.dart';
import 'package:estehlaky/features/profile/presentation/view/profile_view.dart';
import 'package:estehlaky/features/settings/presentation/cubit/devices_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/view/devices_view.dart';
import 'package:estehlaky/features/settings/presentation/view/security_privacy_view.dart';
import 'package:estehlaky/features/settings/presentation/view/settings_view.dart';
import 'package:estehlaky/features/splash/presentation/onboarding/view/onboarding_view.dart';
import 'package:estehlaky/features/splash/presentation/splash/view/splash_view.dart';
import 'package:estehlaky/features/splash/usecases/has_seen_onboarding_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const onBoarding = '/onBoarding';
  static const twoFactor = '/two-factor';
  // Main navigation
  static const home = '/home';
  static const insights = '/insights';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const devices = '/devices';
  // Settings subpages
  static const securityPrivacy = '/security-privacy';

  // Authentication
  static const login = '/login';
  static const signUp = '/sign-up';
  static const verifyOtpView = '/verifyOtpView';
  static const resetPassword = '/reset-password';
  static const newPassword = '/new-password';
  static const registrationSuccess = '/registrationSuccess';
  static const profileView = '/profileView';
  static const changePassword = '/changePasswordView';
}

abstract final class AppRouter {
  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,

    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashView(
          hasSeenOnboarding: getIt<HasSeenOnboardingUseCase>(),
          sessionService: getIt<SessionService>(),
        ),
      ),

      // Onboarding
      GoRoute(
        path: AppRoutes.onBoarding,
        builder: (context, state) => const OnboardingView(),
      ),

      // ==================================================
      // MAIN APP SHELL
      // ==================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),

          // Insights
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Insights'))),
              ),
            ],
          ),

          // Notifications
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) =>
                    const Scaffold(body: Center(child: Text('Notifications'))),
              ),
            ],
          ),

          // Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => getIt<ProfileCubit>()..getProfile(),
                    ),
                    BlocProvider(create: (_) => getIt<SettingsCubit>()),
                  ],
                  child: const SettingsView(),
                ),
              ),
            ],
          ),
        ],
      ),

      // ==================================================
      // SETTINGS SUBPAGES
      // ==================================================
      GoRoute(
        path: AppRoutes.securityPrivacy,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => getIt<SettingsCubit>()),
            BlocProvider(create: (context) => getIt<LoginCubit>()),
          ],
          child: const SecurityPrivacyView(),
        ),
      ),
      GoRoute(
        path: AppRoutes.devices,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<DevicesCubit>(),
          child: const DevicesView(),
        ),
      ),
      GoRoute(
        path: AppRoutes.twoFactor,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;

          return BlocProvider(
            create: (context) => getIt<TwoFactorCubit>(),
            child: TwoFactorView(
              email: extra['email'] as String?,
              phone: extra['phone'] as String?,
              challengeId: extra['challengeId'] as String,
            ),
          );
        },
      ),
      // ==================================================
      // AUTHENTICATION
      // ==================================================

      // Login
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<LoginCubit>(),
          child: const LoginView(),
        ),
      ),

      // Sign Up
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<RegisterCubit>(),
          child: const SignUpView(),
        ),
      ),

      // Reset Password
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<ForgetPasswordViewModel>(),
          child: const ResetPasswordView(),
        ),
      ),

      // Verify OTP
      GoRoute(
        path: AppRoutes.verifyOtpView,
        builder: (context, state) {
          final viewModel = state.extra as ForgetPasswordViewModel;

          return BlocProvider.value(
            value: viewModel,
            child: VerifyOtpView(phoneNumber: viewModel.state.email ?? ''),
          );
        },
      ),

      // Create New Password
      GoRoute(
        path: AppRoutes.newPassword,
        builder: (context, state) => BlocProvider.value(
          value: state.extra as ForgetPasswordViewModel,
          child: const CreateNewPasswordView(),
        ),
      ),

      // Registration Success
      GoRoute(
        path: AppRoutes.registrationSuccess,
        builder: (context, state) => const RegistrationSuccessView(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<ProfileCubit>(),
          child: const ChangePasswordView(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileView,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<ProfileCubit>()..getProfile(),
          child: const ProfileView(),
        ),
      ),
    ],
  );
}
