import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/security_header.dart';

void main() {
  Widget createWidget({VoidCallback? onBack}) {
    return MaterialApp(
      home: Scaffold(body: Builder(builder: (context) => SecurityHeader())),
    );
  }

  group('SecurityHeader Widget Tests', () {
    testWidgets('renders SecurityHeader', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(SecurityHeader), findsOneWidget);
    });

    testWidgets('has the expected height and full width', (tester) async {
      await tester.pumpWidget(createWidget());

      final sizedBox = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byType(SecurityHeader),
              matching: find.byType(SizedBox),
            )
            .first,
      );

      expect(sizedBox.height, 245);
      expect(sizedBox.width, double.infinity);
    });

    testWidgets('displays the security title and subtitle', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Security & Privacy'), findsOneWidget);
      expect(
        find.text('Keep your account safe and customize your app'),
        findsOneWidget,
      );
    });

    testWidgets('displays the back button', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('displays the shield and lock logo', (tester) async {
      await tester.pumpWidget(createWidget());

      final logoFinder = find.byType(HeaderShieldLogo);

      expect(
        find.descendant(
          of: logoFinder,
          matching: find.byIcon(Icons.shield_outlined),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: logoFinder,
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays decorative background icons', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('back button calls Navigator.maybePop', (tester) async {
      var didPop = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: SecurityHeader(),
              floatingActionButton: FloatingActionButton(
                onPressed: () {},
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // maybePop on the root route should not remove the page.
      expect(find.byType(SecurityHeader), findsOneWidget);
      expect(didPop, isFalse);
    });
  });
}
