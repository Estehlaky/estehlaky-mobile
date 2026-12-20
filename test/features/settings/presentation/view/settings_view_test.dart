import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/features/settings/presentation/view/settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late AppLocalizations localization;
  late GoRouter router;

  setUpAll(() async {
    localization = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Widget createTestWidget({double width = 400}) {
    router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsView(),
        ),
        GoRoute(
          path: AppRoutes.securityPrivacy,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Security Privacy Screen')),
          ),
        ),
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(size: Size(width, 800)),
          child: child!,
        );
      },
    );
  }

  tearDown(() {
    router.dispose();
  });

  group('SettingsView Tests', () {
    testWidgets('renders settings screen title', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text(localization.settings), findsOneWidget);
    });

    testWidgets('renders profile information', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('أحمد محمد'), findsOneWidget);
      expect(find.text('ahmed@example.com'), findsOneWidget);
      expect(find.text(localization.editProfile), findsOneWidget);
    });

    testWidgets('renders all settings items', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text(localization.manageHomesAndMeters), findsOneWidget);
      expect(find.text(localization.notificationsAndAlerts), findsOneWidget);
      expect(find.text(localization.subscriptions), findsOneWidget);
      expect(find.text(localization.securityAndPrivacy), findsOneWidget);
      expect(find.text(localization.helpAndSupport), findsOneWidget);
      expect(find.text(localization.aboutApp), findsOneWidget);
    });

    testWidgets('renders settings item icons', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_outlined), findsOneWidget);
      expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
      expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('navigates to security and privacy screen', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text(localization.securityAndPrivacy));

      await tester.pumpAndSettle();

      expect(find.text('Security Privacy Screen'), findsOneWidget);
    });

    testWidgets('renders correctly on small screens', (tester) async {
      await tester.pumpWidget(createTestWidget(width: 320));

      expect(find.text(localization.settings), findsOneWidget);
      expect(find.text(localization.securityAndPrivacy), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders profile avatar', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.person), findsOneWidget);
    });
  });
}
