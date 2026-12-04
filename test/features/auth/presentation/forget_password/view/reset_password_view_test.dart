import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/auth/domain/use_cases/forget_password_usecase.dart';
import 'package:estehlaky/features/auth/domain/use_cases/reset_password_usecase.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/reset_password_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockForgetPasswordUseCase extends Mock implements ForgetPasswordUseCase {}

class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}

void main() {
  late MockForgetPasswordUseCase mockForgetPasswordUseCase;
  late MockResetPasswordUseCase mockResetPasswordUseCase;
  late ForgetPasswordViewModel viewModel;
  GoRouter? router;
  var viewModelClosed = false;

  setUp(() {
    mockForgetPasswordUseCase = MockForgetPasswordUseCase();
    mockResetPasswordUseCase = MockResetPasswordUseCase();
    viewModelClosed = false;
    viewModel = ForgetPasswordViewModel(
      mockForgetPasswordUseCase,
      mockResetPasswordUseCase,
    );
  });

  tearDown(() async {
    if (!viewModelClosed) {
      await viewModel.close();
    }
    router?.dispose();
    router = null;
  });

  Future<void> pumpResetPasswordView(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/reset-password-test',
      routes: [
        GoRoute(
          path: '/reset-password-test',
          builder: (context, state) => BlocProvider.value(
            value: viewModel,
            child: const ResetPasswordView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.verifyOtpView,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('OTP Screen'))),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Login Screen'))),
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

  Future<void> tapSendCode(WidgetTester tester) async {
    final sendCodeButton = find.widgetWithText(ElevatedButton, 'Send Code');
    await tester.ensureVisible(sendCodeButton);
    await tester.pumpAndSettle();
    await tester.tap(sendCodeButton);
  }

  group('ResetPasswordView', () {
    testWidgets('shows the email reset form', (tester) async {
      await pumpResetPasswordView(tester);

      expect(find.text('Reset Password'), findsOneWidget);
      expect(
        find.text('Enter your Email to receive a verification code'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Send Code'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);
    });

    testWidgets('shows validation and skips request when email is empty', (
      tester,
    ) async {
      await pumpResetPasswordView(tester);

      await tapSendCode(tester);
      await tester.pump();

      expect(find.text('Please fill in all fields.'), findsOneWidget);
      verifyNever(
        () => mockForgetPasswordUseCase.execute(email: any(named: 'email')),
      );
    });

    testWidgets('trims email and navigates to OTP after success', (
      tester,
    ) async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => SuccessResponse<void>(null));

      await pumpResetPasswordView(tester);
      await tester.enterText(find.byType(TextField), '  user@example.com  ');
      tester.testTextInput.hide();
      await tester.pump();
      await tapSendCode(tester);
      await tester.pumpAndSettle();

      expect(find.text('OTP Screen'), findsOneWidget);
      expect(viewModel.state.email, 'user@example.com');
      verify(() => mockForgetPasswordUseCase.execute(email: 'user@example.com'))
          .called(1);

      await viewModel.close();
      viewModelClosed = true;
    });

    testWidgets('shows an error when the email request fails', (tester) async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => ErrorResponse<void>('Email was not found'));

      await pumpResetPasswordView(tester);
      await tester.enterText(find.byType(TextField), 'unknown@example.com');
      tester.testTextInput.hide();
      await tester.pump();
      await tapSendCode(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Email was not found'), findsOneWidget);
    });

    testWidgets('navigates back to login', (tester) async {
      await pumpResetPasswordView(tester);

      final backToLogin = find.text('Back to Login');
      await tester.ensureVisible(backToLogin);
      await tester.pumpAndSettle();
      await tester.tap(backToLogin);
      await tester.pumpAndSettle();

      expect(find.text('Login Screen'), findsOneWidget);
    });
  });
}
