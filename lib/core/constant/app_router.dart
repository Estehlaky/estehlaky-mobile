import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/create_new_password_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/reset_password_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/verify_otp_view.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/widgets/registration_success_view.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/view/home_view.dart';
import 'package:estehlaky/features/auth/presentation/login/view/login_view.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_cubit.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/view/signup_view.dart';
import 'package:estehlaky/features/splash/presentation/onboarding/view/onboarding_view.dart';
import 'package:estehlaky/features/splash/presentation/splash/view/splash_view.dart';
import 'package:estehlaky/features/splash/usecases/has_seen_onboarding_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const onBoarding = '/onBoarding';
  static const home = '/home';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const verifyOtpView = '/verifyOtpView';
  static const resetPassword = '/reset-password';
  static const newPassword = '/new-password';
  static const registrationSuccess = '/registrationSuccess';
}

abstract final class AppRouter {
  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashView(
          hasSeenOnboarding: getIt<HasSeenOnboardingUseCase>(),
          sessionService: getIt<SessionService>(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onBoarding,
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<LoginCubit>(),
          child: const LoginView(),
        ),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<RegisterCubit>(),
          child: const SignUpView(),
        ),
      ),

      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<ForgetPasswordViewModel>(),
          child: const ResetPasswordView(),
        ),
      ),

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

      GoRoute(
        path: AppRoutes.newPassword,
        builder: (context, state) => BlocProvider.value(
          value: state.extra as ForgetPasswordViewModel,
          child: const CreateNewPasswordView(),
        ),
      ),

      GoRoute(
        path: AppRoutes.registrationSuccess,
        builder: (context, state) => const RegistrationSuccessView(),
      ),
    ],
  );
}
