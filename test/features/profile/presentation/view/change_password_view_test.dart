import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/utils/app_gradient_button.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/change_password_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/change_password_entity.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:estehlaky/features/profile/presentation/view/change_password_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

class FakeChangePasswordRequestModel extends Fake
    implements ChangePasswordRequestModel {}

void main() {
  late MockProfileCubit mockProfileCubit;
  late StreamController<ProfileState> profileStateController;
  late ProfileState currentProfileState;

  const changedPassword = ChangePasswordEntity(
    success: true,
    statusCode: 200,
    message: 'Password changed successfully',
  );

  setUpAll(() {
    registerFallbackValue(FakeChangePasswordRequestModel());
  });

  setUp(() {
    mockProfileCubit = MockProfileCubit();

    profileStateController = StreamController<ProfileState>.broadcast();
    currentProfileState = ProfileState.initial();

    when(() => mockProfileCubit.state).thenAnswer((_) => currentProfileState);

    when(() => mockProfileCubit.stream)
        .thenAnswer((_) => profileStateController.stream);

    when(() => mockProfileCubit.changePassword(any())).thenAnswer((_) async {});

    when(() => mockProfileCubit.resetChangePasswordState()).thenReturn(null);
  });

  tearDown(() async {
    await profileStateController.close();
  });

  void emitProfileState(ProfileState state) {
    currentProfileState = state;
    profileStateController.add(state);
  }

  Widget createTestWidget() {
    return BlocProvider<ProfileCubit>.value(
      value: mockProfileCubit,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChangePasswordView(),
      ),
    );
  }

  Future<void> enterValidPasswordData(WidgetTester tester) async {
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), 'Current123!');
    await tester.enterText(fields.at(1), 'NewPassword123!');
    await tester.enterText(fields.at(2), 'NewPassword123!');
  }

  group('ChangePasswordView Widget Tests', () {
    testWidgets('should display change password screen', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      expect(find.text(localization.changePassword), findsWidgets);
      expect(find.text(localization.changePasswordDescription), findsOneWidget);
      expect(find.byIcon(Icons.lock_reset_rounded), findsOneWidget);
    });

    testWidgets('should display three password fields', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextFormField), findsNWidgets(3));
    });

    testWidgets('should hide all passwords by default', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final fields = tester.widgetList<TextField>(
        find.descendant(
          of: find.byType(TextFormField),
          matching: find.byType(TextField),
        ),
      );

      for (final field in fields) {
        expect(field.obscureText, isTrue);
      }
    });

    testWidgets('should toggle current password visibility', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final visibilityButtons = find.byIcon(Icons.visibility_off_outlined);

      await tester.tap(visibilityButtons.first);
      await tester.pump();

      final currentPasswordField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(TextFormField).first,
          matching: find.byType(TextField),
        ),
      );

      expect(currentPasswordField.obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('should toggle new password visibility', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final visibilityButtons = find.byIcon(Icons.visibility_off_outlined);

      await tester.tap(visibilityButtons.at(1));
      await tester.pump();

      final newPasswordField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(TextFormField).at(1),
          matching: find.byType(TextField),
        ),
      );

      expect(newPasswordField.obscureText, isFalse);
    });

    testWidgets('should toggle confirm password visibility', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final visibilityButtons = find.byIcon(Icons.visibility_off_outlined);

      await tester.tap(visibilityButtons.at(2));
      await tester.pump();

      final confirmPasswordField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(TextFormField).at(2),
          matching: find.byType(TextField),
        ),
      );

      expect(confirmPasswordField.obscureText, isFalse);
    });

    testWidgets('should show validation errors when fields are empty', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      final submitButton = find.byType(AppGradientButton);

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(
        find.text(localization.pleaseEnterCurrentPassword),
        findsOneWidget,
      );
      expect(find.text(localization.pleaseEnterNewPassword), findsOneWidget);
      expect(find.text(localization.pleaseConfirmPassword), findsOneWidget);

      verifyNever(() => mockProfileCubit.changePassword(any()));
    });

    testWidgets('should reject new password shorter than 8 characters', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Current123!');
      await tester.enterText(fields.at(1), 'Short1!');
      await tester.enterText(fields.at(2), 'Short1!');

      final submitButton = find.byType(AppGradientButton);

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(find.text(localization.passwordMinimumLength), findsOneWidget);

      verifyNever(() => mockProfileCubit.changePassword(any()));
    });

    testWidgets('should reject new password equal to current password', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'SamePassword123!');
      await tester.enterText(fields.at(1), 'SamePassword123!');
      await tester.enterText(fields.at(2), 'SamePassword123!');

      final submitButton = find.byType(AppGradientButton);

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(
        find.text(localization.newPasswordMustBeDifferent),
        findsOneWidget,
      );

      verifyNever(() => mockProfileCubit.changePassword(any()));
    });

    testWidgets('should reject mismatched confirm password', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Current123!');
      await tester.enterText(fields.at(1), 'NewPassword123!');
      await tester.enterText(fields.at(2), 'Different123!');

      final submitButton = find.byType(AppGradientButton);

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(find.text(localization.passwordsDoNotMatch), findsOneWidget);

      verifyNever(() => mockProfileCubit.changePassword(any()));
    });

    testWidgets('should call changePassword with valid form data', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      await enterValidPasswordData(tester);

      AppLocalizations.of(tester.element(find.byType(ChangePasswordView)));

      final submitButton = find.byType(AppGradientButton);

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      await tester.pump();

      final captured = verify(
        () => mockProfileCubit.changePassword(captureAny()),
      ).captured;

      final request = captured.first as ChangePasswordRequestModel;

      expect(request.currentPassword, 'Current123!');
      expect(request.newPassword, 'NewPassword123!');
    });

    testWidgets('should disable password fields while loading', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final loadingState = ProfileState.initial().copyWith(
        changePassword: BaseState<ChangePasswordEntity>.loading(),
      );

      emitProfileState(loadingState);
      await tester.pump();

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      for (final field in fields) {
        expect(field.enabled, isFalse);
      }

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      expect(find.text(localization.changingPassword), findsOneWidget);
    });

    testWidgets('should not submit again while loading', (tester) async {
      final loadingState = ProfileState.initial().copyWith(
        changePassword: BaseState<ChangePasswordEntity>.loading(),
      );

      currentProfileState = loadingState;

      await tester.pumpWidget(createTestWidget());

      final fields = find.byType(TextFormField);

      expect(tester.widget<TextFormField>(fields.first).enabled, isFalse);

      verifyNever(() => mockProfileCubit.changePassword(any()));
    });

    testWidgets('should clear password fields after success', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await enterValidPasswordData(tester);

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      await tester.ensureVisible(find.text(localization.changePassword).last);
      await tester.tap(find.text(localization.changePassword).last);
      await tester.pump();

      final successState = ProfileState.initial().copyWith(
        changePassword: BaseState<ChangePasswordEntity>.success(
          changedPassword,
        ),
      );

      emitProfileState(successState);
      await tester.pump();

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      for (final field in fields) {
        expect(field.controller!.text, isEmpty);
      }

      verify(() => mockProfileCubit.resetChangePasswordState()).called(1);
    });

    testWidgets('should display error message after failure', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final localization = AppLocalizations.of(
        tester.element(find.byType(ChangePasswordView)),
      );

      final errorState = ProfileState.initial().copyWith(
        changePassword: BaseState<ChangePasswordEntity>.error(
          'Something went wrong',
        ),
      );

      emitProfileState(errorState);
      await tester.pump();

      expect(find.text(localization.passwordChangeFailed), findsOneWidget);

      verify(() => mockProfileCubit.resetChangePasswordState()).called(1);
    });
  });
}
