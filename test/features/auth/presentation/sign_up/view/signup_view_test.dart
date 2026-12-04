import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_request_entity.dart';
import 'package:estehlaky/features/auth/domain/entities/register_entities/register_response_entity.dart';
import 'package:estehlaky/features/auth/domain/use_cases/register_use_case.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/cubit/register_cubit.dart';
import 'package:estehlaky/features/auth/presentation/sign_up/view/signup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class FakeRegisterRequestEntity extends Fake implements RegisterRequestEntity {}

void main() {
  late MockRegisterUseCase mockRegisterUseCase;
  late RegisterCubit registerCubit;
  GoRouter? router;

  const registerResponse = RegisterResponseEntity(
    data: null,
    success: true,
    statusCode: 201,
    message: 'Registration successful',
  );

  setUpAll(() {
    registerFallbackValue(FakeRegisterRequestEntity());
  });

  setUp(() {
    mockRegisterUseCase = MockRegisterUseCase();
    registerCubit = RegisterCubit(mockRegisterUseCase);
  });

  tearDown(() async {
    await registerCubit.close();
    router?.dispose();
    router = null;
  });

  Future<void> pumpSignUpView(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/sign-up-test',
      routes: [
        GoRoute(
          path: '/sign-up-test',
          builder: (context, state) => BlocProvider.value(
            value: registerCubit,
            child: const SignUpView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.registrationSuccess,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Registration Success Screen')),
          ),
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
  }

  Future<void> enterForm(
    WidgetTester tester, {
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), fullName);
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), phone);
    await tester.enterText(fields.at(3), password);
    await tester.enterText(fields.at(4), confirmPassword);
    tester.testTextInput.hide();
    await tester.pump();
  }

  Future<void> tapCreateAccount(WidgetTester tester) async {
    final submitButton = find.widgetWithText(
      ElevatedButton,
      'Create an account',
    );
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
  }

  group('SignUpView', () {
    testWidgets('shows all registration fields and submit button', (
      tester,
    ) async {
      await pumpSignUpView(tester);

      expect(find.text('Enter your details to get started'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(5));
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, 'Create an account'),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows validation and skips registration when fields are empty',
      (tester) async {
        await pumpSignUpView(tester);

        await tapCreateAccount(tester);
        await tester.pump();

        expect(find.text('Please fill in all fields.'), findsOneWidget);
        verifyNever(() => mockRegisterUseCase(any()));
      },
    );

    testWidgets('shows validation when passwords do not match', (tester) async {
      await pumpSignUpView(tester);
      await enterForm(
        tester,
        fullName: 'Test User',
        email: 'user@example.com',
        phone: '01012345678',
        password: 'password-one',
        confirmPassword: 'password-two',
      );

      await tapCreateAccount(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Passwords do not match'), findsOneWidget);
      verifyNever(() => mockRegisterUseCase(any()));
    });

    testWidgets('shows server error when registration fails', (tester) async {
      when(() => mockRegisterUseCase(any())).thenAnswer(
        (_) async => ErrorResponse<RegisterResponseEntity>('Email is taken'),
      );

      await pumpSignUpView(tester);
      await enterForm(
        tester,
        fullName: 'Test User',
        email: 'user@example.com',
        phone: '01012345678',
        password: 'secure-password',
        confirmPassword: 'secure-password',
      );

      await tapCreateAccount(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Email is taken'), findsOneWidget);
    });

    testWidgets('submits registration details and navigates on success', (
      tester,
    ) async {
      when(() => mockRegisterUseCase(any())).thenAnswer(
        (_) async => SuccessResponse<RegisterResponseEntity>(registerResponse),
      );

      await pumpSignUpView(tester);
      await enterForm(
        tester,
        fullName: '  Test User  ',
        email: '  user@example.com  ',
        phone: '  01012345678  ',
        password: 'secure-password',
        confirmPassword: 'secure-password',
      );

      await tapCreateAccount(tester);
      await tester.pumpAndSettle();

      expect(find.text('Registration Success Screen'), findsOneWidget);

      final request =
          verify(() => mockRegisterUseCase(captureAny())).captured.single
              as RegisterRequestEntity;
      expect(request.fullName, 'Test User');
      expect(request.email, 'user@example.com');
      expect(request.phone, '01012345678');
      expect(request.password, 'secure-password');
      expect(request.language, 'en');
    });
  });
}
