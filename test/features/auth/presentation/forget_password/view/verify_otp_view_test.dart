import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/auth/domain/use_cases/forget_password_usecase.dart';
import 'package:estehlaky/features/auth/domain/use_cases/reset_password_usecase.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/verify_otp_view.dart';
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

  Future<void> pumpVerifyOtpView(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/verify-otp-test',
      routes: [
        GoRoute(
          path: '/verify-otp-test',
          builder: (context, state) => BlocProvider.value(
            value: viewModel,
            child: const VerifyOtpView(phoneNumber: 'user@example.com'),
          ),
        ),
        GoRoute(
          path: AppRoutes.newPassword,
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('New Password Screen'))),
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

  Future<void> tapVerify(WidgetTester tester) async {
    final verifyButton = find.widgetWithText(ElevatedButton, 'Verify');
    await tester.ensureVisible(verifyButton);
    await tester.pumpAndSettle();
    await tester.tap(verifyButton);
  }

  Future<void> closeViewModel(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await viewModel.close();
    viewModelClosed = true;
  }

  group('VerifyOtpView', () {
    testWidgets('shows the destination and resend countdown', (tester) async {
      await pumpVerifyOtpView(tester);

      expect(find.text('Verify your phone number'), findsOneWidget);
      expect(
        find.text('Enter the code sent to\nuser@example.com'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(6));
      expect(find.text('Resend code (00:30)'), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);

      final resendButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Resend code (00:30)'),
      );
      expect(resendButton.onPressed, isNull);
    });

    testWidgets('requires a complete OTP before navigating', (tester) async {
      await pumpVerifyOtpView(tester);

      final otpFields = find.byType(TextField);
      await tester.enterText(otpFields.at(0), '1');
      await tester.enterText(otpFields.at(1), '2');
      await tester.enterText(otpFields.at(2), '3');
      tester.testTextInput.hide();
      await tester.pump();

      await tapVerify(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Please enter the complete verification code'),
        findsOneWidget,
      );
      expect(find.text('New Password Screen'), findsNothing);
      expect(viewModel.state.otp, isEmpty);
    });

    testWidgets('stores a complete OTP and navigates to password reset', (
      tester,
    ) async {
      await pumpVerifyOtpView(tester);

      final otpFields = find.byType(TextField);
      for (var index = 0; index < 6; index++) {
        await tester.enterText(otpFields.at(index), '${index + 1}');
      }
      tester.testTextInput.hide();
      await tester.pump();

      await tapVerify(tester);
      await tester.pumpAndSettle();

      expect(find.text('New Password Screen'), findsOneWidget);
      expect(viewModel.state.otp, '123456');
    });

    testWidgets('resends OTP after the countdown completes', (tester) async {
      when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
          .thenAnswer((_) async => SuccessResponse<void>(null));

      await viewModel.checkEmail('user@example.com');
      await pumpVerifyOtpView(tester);

      await tester.pump(const Duration(seconds: 30));
      await tester.pump();

      expect(find.text('Resend code (00:00)'), findsOneWidget);

      final resendButton = find.widgetWithText(
        TextButton,
        'Resend code (00:00)',
      );

      expect(tester.widget<TextButton>(resendButton).onPressed, isNotNull);

      await tester.tap(resendButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('A new verification code has been sent.'),
        findsOneWidget,
      );

      expect(viewModel.state.remainingSeconds, 30);

      verify(() => mockForgetPasswordUseCase.execute(email: 'user@example.com'))
          .called(2);

      await closeViewModel(tester);
    });
  });
}
