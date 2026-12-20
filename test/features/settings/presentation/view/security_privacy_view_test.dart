import 'package:bloc_test/bloc_test.dart';
import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/session/session_service.dart';
import 'package:estehlaky/core/ui/theme_cubit.dart';
import 'package:estehlaky/features/auth/data/models/login_model/login_user_model.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:estehlaky/features/settings/presentation/view/security_privacy_view.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/security_header.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/confirm_email_card.dart';
import 'package:estehlaky/shared/theme_settings/language_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {
  MockSettingsCubit();

  @override
  SettingsState get state => SettingsState.initial();

  @override
  Future<void> checkEmailVerificationStatus() async {}

  @override
  Future<void> loadTwoFactorStatus() async {}

  @override
  Future<void> enableTwoFactor() async {}

  @override
  Future<void> disableTwoFactor(String password) async {}

  @override
  void resetTwoFactorState() {}
}

class MockThemeCubit extends MockCubit<ThemeMode> implements ThemeCubit {
  MockThemeCubit();

  @override
  ThemeMode get state => ThemeMode.system;

  @override
  void setThemeMode(ThemeMode mode) {}

  @override
  void toggleTheme(bool isDark) {}
}

class MockLanguageCubit extends MockCubit<Locale> implements LanguageCubit {
  MockLanguageCubit();

  @override
  Locale get state => const Locale('en');

  @override
  Future<void> changeLanguage(String languageCode) async {}
}

class FakeSessionService extends Fake implements SessionService {
  @override
  Future<LoginUserModel?> getUserData() async => null;
}

void main() {
  late MockSettingsCubit settingsCubit;
  late MockThemeCubit themeCubit;
  late MockLanguageCubit languageCubit;

  setUp(() {
    settingsCubit = MockSettingsCubit();
    themeCubit = MockThemeCubit();
    languageCubit = MockLanguageCubit();

    getIt.registerSingleton<SessionService>(FakeSessionService());
  });

  tearDown(() async {
    await settingsCubit.close();
    await themeCubit.close();
    await languageCubit.close();
    await getIt.reset();
  });

  Widget createWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<LanguageCubit>.value(value: languageCubit),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const SecurityPrivacyView(),
      ),
    );
  }

  group('SecurityPrivacyView Widget Tests', () {
    testWidgets('renders security privacy screen', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      expect(find.byType(SecurityPrivacyView), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('renders security header', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      expect(find.byType(SecurityHeader), findsOneWidget);
    });

    testWidgets('renders email confirmation card', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      expect(find.byType(ConfirmEmailCard), findsOneWidget);
    });

    testWidgets('renders two factor section', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(SecurityPrivacyView)),
      );

      expect(find.text(l10n.twoFactorAuthentication), findsOneWidget);
    });

    testWidgets('renders devices section', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(SecurityPrivacyView)),
      );

      expect(find.text(l10n.devicesTitle), findsOneWidget);
      expect(find.byIcon(Icons.devices_rounded), findsOneWidget);
    });

    testWidgets('renders theme and language sections', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(SecurityPrivacyView)),
      );

      expect(find.text(l10n.theme), findsOneWidget);
      expect(find.text(l10n.language), findsOneWidget);
    });

    testWidgets('renders privacy footer', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(SecurityPrivacyView)),
      );

      expect(find.text(l10n.privacyPriority), findsOneWidget);
    });

    testWidgets('does not throw layout exceptions on small screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(createWidget());
      await tester.pump();

      expect(tester.takeException(), isNull);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
