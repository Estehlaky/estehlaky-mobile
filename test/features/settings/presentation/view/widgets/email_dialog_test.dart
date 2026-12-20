import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/email_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
                showDialog<String>(
                  context: context,
                  builder: (_) => const EmailOtpDialog(),
                );
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      ),
    );
  }

  group('EmailOtpDialog Widget Tests', () {
    testWidgets('renders dialog title and description', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EmailOtpDialog)),
      );

      expect(find.text(l10n.verifyYourEmail), findsOneWidget);
      expect(find.text(l10n.enterEmailVerificationCode), findsOneWidget);
    });

    testWidgets('renders OTP text field', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.keyboardType, TextInputType.number);
      expect(textField.textAlign, TextAlign.center);
      expect(textField.maxLength, 6);
      expect(textField.autofocus, isTrue);
    });

    testWidgets('uses digit-only input formatter', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(
        textField.inputFormatters,
        contains(isA<FilteringTextInputFormatter>()),
      );

      expect(
        textField.inputFormatters,
        contains(isA<LengthLimitingTextInputFormatter>()),
      );
    });

    testWidgets('does not close dialog when OTP is shorter than 6 digits', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EmailOtpDialog)),
      );

      await tester.enterText(find.byType(TextField), '12345');
      await tester.tap(find.text(l10n.verify));
      await tester.pumpAndSettle();

      expect(find.byType(EmailOtpDialog), findsOneWidget);
    });

    testWidgets('closes dialog and returns OTP when 6 digits are entered', (
      tester,
    ) async {
      String? returnedOtp;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    returnedOtp = await showDialog<String>(
                      context: context,
                      builder: (_) => const EmailOtpDialog(),
                    );
                  },
                  child: const Text('Open Dialog'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EmailOtpDialog)),
      );

      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.text(l10n.verify));
      await tester.pumpAndSettle();

      expect(returnedOtp, '123456');
      expect(find.byType(EmailOtpDialog), findsNothing);
    });

    testWidgets('trims OTP before returning it', (tester) async {
      String? returnedOtp;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    returnedOtp = await showDialog<String>(
                      context: context,
                      builder: (_) => const EmailOtpDialog(),
                    );
                  },
                  child: const Text('Open Dialog'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EmailOtpDialog)),
      );

      await tester.enterText(find.byType(TextField), ' 123456 ');
      await tester.tap(find.text(l10n.verify));
      await tester.pumpAndSettle();

      expect(returnedOtp, '123456');
    });

    testWidgets('closes dialog when cancel is tapped', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(EmailOtpDialog)),
      );

      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      expect(find.byType(EmailOtpDialog), findsNothing);
    });
  });
}
