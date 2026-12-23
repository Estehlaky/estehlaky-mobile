import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_data_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/login_entities/login_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/login_use_case.dart';
import 'package:estehlaky/features/auth/domain/use_cases/verify_two_factor_use_case.dart';
import 'package:estehlaky/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:estehlaky/features/auth/presentation/login/view/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockVerifyTwoFactorUseCase extends Mock
    implements VerifyTwoFactorUseCase {}

class FakeLoginRequestEntity extends Fake implements LoginRequestEntity {}

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late MockVerifyTwoFactorUseCase mockVerifyTwoFactorUseCase;
  late LoginCubit loginCubit;

  GoRouter? router;

  const loginResponse = LoginResponseEntity(
    data: LoginDataEntity(twoFactorRequired: false),
    success: true,
    statusCode: 200,
    message: 'Login successful',
  );

  setUpAll(() {
    registerFallbackValue(FakeLoginRequestEntity());
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockVerifyTwoFactorUseCase = MockVerifyTwoFactorUseCase();

    loginCubit = LoginCubit(mockLoginUseCase, mockVerifyTwoFactorUseCase);
  });

  tearDown(() async {
    await loginCubit.close();
    router?.dispose();
    router = null;
  });

  Future<void> pumpLoginView(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/login-test',
      routes: [
        GoRoute(
          path: '/login-test',
          builder: (context, state) =>
              BlocProvider.value(value: loginCubit, child: const LoginView()),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Home Screen'))),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Reset Password Screen')),
          ),
        ),
        GoRoute(
          path: AppRoutes.signUp,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Sign Up Screen'))),
        ),
        GoRoute(
          path: AppRoutes.twoFactor,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Two Factor Screen'))),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> enterCredentials(
    WidgetTester tester, {
    required String identifier,
    required String password,
  }) async {
    await tester.enterText(find.byType(TextField).at(0), identifier);
    await tester.enterText(find.byType(TextField).at(1), password);

    tester.testTextInput.hide();
    await tester.pump();
  }

  Future<void> tapSignIn(WidgetTester tester) async {
    final signInButton = find.text('Sign in');

    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);
    await tester.pump();
  }

  Finder createAccountLink() {
    return find.byWidgetPredicate(
      (widget) =>
          widget is RichText &&
          widget.text.toPlainText().contains('Create an account'),
    );
  }

  group('LoginView', () {
    testWidgets('should display login form correctly', (tester) async {
      await pumpLoginView(tester);

      expect(find.text('Estehlaky'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(createAccountLink(), findsOneWidget);
    });

    testWidgets('should show validation when fields are empty', (tester) async {
      await pumpLoginView(tester);

      await tapSignIn(tester);

      await tester.pumpAndSettle();

      expect(
        find.text('Please enter your email/phone and password.'),
        findsOneWidget,
      );

      verifyNever(() => mockLoginUseCase(any()));
    });

    testWidgets('should submit phone credentials and display custom error', (
      tester,
    ) async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => ErrorResponse<LoginResponseEntity>('Invalid credentials'),
      );

      await pumpLoginView(tester);

      await enterCredentials(
        tester,
        identifier: '  01012345678  ',
        password: 'wrong-password',
      );

      await tapSignIn(tester);
      await tester.pumpAndSettle();

      expect(
        find.text('Invalid email/phone number or password. Please try again.'),
        findsOneWidget,
      );

      final request =
          verify(() => mockLoginUseCase(captureAny())).captured.single
              as LoginRequestEntity;

      expect(request.email, isNull);
      expect(request.phone, '01012345678');
      expect(request.password, 'wrong-password');
    });

    testWidgets('should submit email credentials and navigate home', (
      tester,
    ) async {
      when(() => mockLoginUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<LoginResponseEntity>(loginResponse),
      );

      await pumpLoginView(tester);

      await enterCredentials(
        tester,
        identifier: '  test@example.com  ',
        password: 'correct-password',
      );

      await tapSignIn(tester);
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);

      final request =
          verify(() => mockLoginUseCase(captureAny())).captured.single
              as LoginRequestEntity;

      expect(request.email, 'test@example.com');
      expect(request.phone, isNull);
      expect(request.password, 'correct-password');
    });

    testWidgets('should navigate to password recovery', (tester) async {
      await pumpLoginView(tester);

      final forgotPassword = find.text('Forgot password?');

      await tester.ensureVisible(forgotPassword);
      await tester.pumpAndSettle();
      await tester.tap(forgotPassword);
      await tester.pumpAndSettle();

      expect(find.text('Reset Password Screen'), findsOneWidget);
    });

    testWidgets('should navigate to account creation', (tester) async {
      await pumpLoginView(tester);

      final createAccount = createAccountLink();

      await tester.ensureVisible(createAccount);
      await tester.pumpAndSettle();
      await tester.tap(createAccount);
      await tester.pumpAndSettle();

      expect(find.text('Sign Up Screen'), findsOneWidget);
    });
  });
}
