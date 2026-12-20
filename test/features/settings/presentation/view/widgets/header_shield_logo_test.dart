import 'package:estehlaky/features/settings/presentation/view/widgets/header_shield_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: HeaderShieldLogo()));
  }

  group('HeaderShieldLogo Widget Tests', () {
    testWidgets('renders HeaderShieldLogo', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(HeaderShieldLogo), findsOneWidget);
    });

    testWidgets('renders shield icon', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
    });

    testWidgets('renders lock icon', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    });

    testWidgets('renders both icons with correct colors', (tester) async {
      await tester.pumpWidget(createWidget());

      final shield = tester.widget<Icon>(find.byIcon(Icons.shield_outlined));

      final lock = tester.widget<Icon>(find.byIcon(Icons.lock_rounded));

      expect(shield.color, Colors.white);
      expect(shield.size, 100);

      expect(lock.color, Colors.white);
      expect(lock.size, 40);
    });

    testWidgets('has the correct dimensions', (tester) async {
      await tester.pumpWidget(createWidget());

      final sizedBox = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byType(HeaderShieldLogo),
              matching: find.byType(SizedBox),
            )
            .first,
      );

      expect(sizedBox.width, 97);
      expect(sizedBox.height, 89);
    });
  });
}
