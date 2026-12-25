import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestWidget({
    required Widget child,
    List<Locale> locales = const [Locale('en'), Locale('ar')],
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: locales,
      locale: const Locale('en'),
      home: Scaffold(body: child),
    );
  }

  group('ProfileHeader', () {
    testWidgets('should display user name', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const ProfileHeader(name: 'Hesham Mohamed')),
      );

      expect(find.text('Hesham Mohamed'), findsOneWidget);
    });

    testWidgets('should display edit profile title and subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(child: const ProfileHeader(name: 'Hesham')),
      );

      final context = tester.element(find.byType(ProfileHeader));
      final localization = AppLocalizations.of(context);

      expect(find.text(localization.editProfile), findsOneWidget);
      expect(find.text(localization.updatePersonalInformation), findsOneWidget);
    });

    testWidgets('should display default profile icon when image is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(child: const ProfileHeader(name: 'Hesham')),
      );

      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });

    testWidgets('should display camera button', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const ProfileHeader(name: 'Hesham')),
      );

      expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
    });

    testWidgets('should call onPickImage when camera button is tapped', (
      tester,
    ) async {
      var isCalled = false;

      await tester.pumpWidget(
        createTestWidget(
          child: ProfileHeader(
            name: 'Hesham',
            onPickImage: () {
              isCalled = true;
            },
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.camera_alt_rounded));
      await tester.pump();

      expect(isCalled, true);
    });

    testWidgets('should navigate back when back button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('ar')],
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    const Text('Previous Screen'),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Scaffold(
                              body: ProfileHeader(name: 'Hesham'),
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Profile'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Previous Screen'), findsOneWidget);
    });
  });
}
