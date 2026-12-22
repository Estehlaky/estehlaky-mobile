import 'package:bloc_test/bloc_test.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';

import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';

import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';

import 'package:estehlaky/features/settings/presentation/view/settings_view.dart';

// ==================== MOCKS ====================

class MockSecureStorageService extends Mock implements SecureStorageService {}

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {}
// ==================== TESTS ====================

void main() {
  final getIt = GetIt.instance;

  late AppLocalizations localization;
  late AppLocalizations arabicLocalization;

  late GoRouter router;

  late MockSecureStorageService mockSecureStorage;
  late MockProfileCubit mockProfileCubit;
  late MockSettingsCubit mockSettingsCubit;

  // ==================== LOCALIZATION ====================

  setUpAll(() async {
    localization = await AppLocalizations.delegate.load(const Locale('en'));

    arabicLocalization = await AppLocalizations.delegate.load(
      const Locale('ar'),
    );
  });

  // ==================== SETUP ====================

  setUp(() {
    mockSecureStorage = MockSecureStorageService();
    mockProfileCubit = MockProfileCubit();
    mockSettingsCubit = MockSettingsCubit();

    // Important: MockCubit state must be initialized.
    when(() => mockProfileCubit.state).thenReturn(ProfileState.initial());

    when(() => mockSettingsCubit.state).thenReturn(SettingsState.initial());

    // Secure storage
    when(() => mockSecureStorage.get(any())).thenAnswer((_) async => '');

    when(() => mockSecureStorage.save(any(), any())).thenAnswer((_) async {});

    when(() => mockSecureStorage.delete(any())).thenAnswer((_) async {});

    // Profile
    when(() => mockProfileCubit.getProfile()).thenAnswer((_) async {});

    getIt.registerSingleton<SecureStorageService>(mockSecureStorage);
  });

  // ==================== TEST WIDGET ====================

  Widget createTestWidget({
    double width = 400,
    Locale locale = const Locale('en'),
  }) {
    router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider<ProfileCubit>.value(value: mockProfileCubit),
                BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
              ],
              child: const SettingsView(),
            );
          },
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
      locale: locale,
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

  // ==================== CLEANUP ====================

  tearDown(() async {
    router.dispose();
    await getIt.reset();
  });

  // ==================== SETTINGS VIEW TESTS ====================

  group('SettingsView Tests', () {
    testWidgets('renders settings screen title', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text(localization.settings), findsOneWidget);
    });

    testWidgets('renders profile information', (tester) async {
      await tester.pumpWidget(createTestWidget());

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

    // ==================== ARABIC LOCALIZATION ====================

    testWidgets('renders settings in Arabic', (tester) async {
      await tester.pumpWidget(createTestWidget(locale: const Locale('ar')));

      expect(find.text(arabicLocalization.settings), findsOneWidget);

      expect(find.text(arabicLocalization.securityAndPrivacy), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // ==================== PROFILE STORAGE ====================

    testWidgets('loads profile image from secure storage', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.pumpAndSettle();

      verify(() => mockSecureStorage.get(any()))
          .called(greaterThanOrEqualTo(1));
    });
  });
}
