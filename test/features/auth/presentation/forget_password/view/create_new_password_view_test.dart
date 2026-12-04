import 'package:estehlaky/config/base_response/base_response.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/auth/domain/use_cases/forget_password_usecase.dart';
import 'package:estehlaky/features/auth/domain/use_cases/reset_password_usecase.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/cubit/forget_password_view_model.dart';
import 'package:estehlaky/features/auth/presentation/forget_password/view/create_new_password_view.dart';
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

  setUp(() {
    mockForgetPasswordUseCase = MockForgetPasswordUseCase();
    mockResetPasswordUseCase = MockResetPasswordUseCase();
    viewModel = ForgetPasswordViewModel(
      mockForgetPasswordUseCase,
      mockResetPasswordUseCase,
    );
  });

  tearDown(() async {
    await viewModel.close();
  });

  Future<void> prepareForReset() async {
    when(() => mockForgetPasswordUseCase.execute(email: any(named: 'email')))
        .thenAnswer((_) async => SuccessResponse<void>(null));

    await viewModel.checkEmail('tester@example.com');
    viewModel.onOtpChanged('123456');
  }

  Future<GoRouter> pumpCreateNewPasswordView(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/new-password-test',
      routes: [
        GoRoute(
          path: '/new-password-test',
          builder: (context, state) => BlocProvider.value(
            value: viewModel,
            child: const CreateNewPasswordView(),
          ),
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

    return router;
  }

  group('CreateNewPasswordView', () {
    testWidgets('shows password fields and submit button', (tester) async {
      await pumpCreateNewPasswordView(tester);

      expect(find.text('Create New Password'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('New Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.text('Set Password'), findsOneWidget);
    });

    testWidgets('shows validation when either password is empty', (
      tester,
    ) async {
      await pumpCreateNewPasswordView(tester);

      await tester.tap(find.text('Set Password'));
      await tester.pump();

      expect(find.text('Please fill in all fields.'), findsOneWidget);
      verifyNever(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });

    testWidgets('shows validation when passwords do not match', (tester) async {
      await pumpCreateNewPasswordView(tester);

      await tester.enterText(find.byType(TextField).at(0), 'password-one');
      await tester.enterText(find.byType(TextField).at(1), 'password-two');
      tester.testTextInput.hide();
      await tester.pump();
      await tester.tap(find.text('Set Password'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Passwords do not match'), findsOneWidget);
      verifyNever(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });

    testWidgets('submits matching passwords and shows success dialog', (
      tester,
    ) async {
      await prepareForReset();
      when(
        () => mockResetPasswordUseCase.execute(
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async => SuccessResponse<void>(null));

      await pumpCreateNewPasswordView(tester);

      await tester.enterText(
        find.byType(TextField).at(0),
        '  strong-password  ',
      );
      await tester.enterText(find.byType(TextField).at(1), 'strong-password');
      tester.testTextInput.hide();
      await tester.pump();
      await tester.tap(find.text('Set Password'));
      await tester.pumpAndSettle();

      expect(find.text('Password Reset Successfully'), findsOneWidget);
      verify(
        () => mockResetPasswordUseCase.execute(
          email: 'tester@example.com',
          phone: null,
          otp: '123456',
          newPassword: 'strong-password',
        ),
      ).called(1);
    });
  });
}
