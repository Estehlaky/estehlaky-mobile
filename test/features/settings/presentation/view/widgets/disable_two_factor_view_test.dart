import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/disable_two_factor_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String? confirmedPassword;
  late bool isCancelled;

  setUp(() {
    confirmedPassword = null;
    isCancelled = false;
  });

  Widget createWidget() {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => DisableTwoFactorDialog(
                    onCancel: () {
                      isCancelled = true;
                      Navigator.pop(context);
                    },
                    onConfirm: (password) {
                      confirmedPassword = password;
                    },
                  ),
                );
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );
  }

  group('DisableTwoFactorDialog Widget Tests', () {
    testWidgets('renders dialog title and password field', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DisableTwoFactorDialog)),
      );

      expect(find.text(l10n.disableTwoFactorTitle), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(l10n.currentPassword), findsOneWidget);
    });

    testWidgets('password is hidden initially', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.obscureText, isTrue);
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('toggles password visibility', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('does not confirm when password is empty', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DisableTwoFactorDialog)),
      );

      await tester.tap(find.text(l10n.confirm));
      await tester.pump();

      expect(confirmedPassword, isNull);
      expect(find.byType(DisableTwoFactorDialog), findsOneWidget);
    });

    testWidgets('calls onConfirm with trimmed password', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '  Password123  ');

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DisableTwoFactorDialog)),
      );

      await tester.tap(find.text(l10n.confirm));
      await tester.pump();

      expect(confirmedPassword, 'Password123');
    });

    testWidgets('calls onCancel when cancel button is tapped', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DisableTwoFactorDialog)),
      );

      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      expect(isCancelled, isTrue);
      expect(find.byType(DisableTwoFactorDialog), findsNothing);
    });
  });
}
