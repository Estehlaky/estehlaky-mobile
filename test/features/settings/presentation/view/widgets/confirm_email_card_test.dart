import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/settings_state.dart';
import 'package:estehlaky/features/settings/presentation/view/widgets/confirm_email_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {
  MockSettingsCubit();

  SettingsState _state = SettingsState.initial();

  @override
  SettingsState get state => _state;

  @override
  Future<void> requestEmailConfirmation() async {}

  @override
  Future<void> verifyEmail(String otp) async {}

  void updateState(SettingsState newState) {
    _state = newState;
  }
}

void main() {
  late MockSettingsCubit cubit;

  setUp(() {
    cubit = MockSettingsCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget createWidget() {
    return BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: ConfirmEmailCard(email: 'test@example.com')),
      ),
    );
  }

  group('ConfirmEmailCard Widget Tests', () {
    testWidgets('renders email address', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('renders confirmation button', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(ConfirmEmailCard)),
      );

      expect(find.text(l10n.confirmEmailTitle), findsNWidgets(2));
    });

    testWidgets('shows warning badge when email is not verified', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.warning_rounded), findsOneWidget);
    });

    testWidgets('shows verified badge when email is verified', (tester) async {
      cubit.updateState(
        SettingsState.initial().copyWith(
          emailVerificationStatus: BaseState<bool>.success(true),
        ),
      );

      await tester.pumpWidget(createWidget());

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('disables confirmation button when email is verified', (
      tester,
    ) async {
      cubit.updateState(
        SettingsState.initial().copyWith(
          emailVerificationStatus: BaseState<bool>.success(true),
        ),
      );

      await tester.pumpWidget(createWidget());

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

      expect(button.onPressed, isNull);
    });

    testWidgets('disables confirmation button while loading', (tester) async {
      cubit.updateState(
        SettingsState.initial().copyWith(
          emailVerificationStatus: BaseState<bool>.loading(),
        ),
      );

      await tester.pumpWidget(createWidget());

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays email correctly when card is rendered', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.textContaining('@'), findsOneWidget);
    });
  });
}
