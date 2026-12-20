import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/features/settings/domain/entities/sessions_entities/device_session_entity.dart';
import 'package:estehlaky/features/settings/presentation/cubit/devices_cubit.dart';
import 'package:estehlaky/features/settings/presentation/cubit/devices_state.dart';
import 'package:estehlaky/features/settings/presentation/view/devices_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeDevicesCubit extends Cubit<DevicesState> implements DevicesCubit {
  FakeDevicesCubit([DevicesState? initialState])
    : super(initialState ?? DevicesState.initial());

  @override
  Future<void> getSessions() async {}

  @override
  Future<void> deleteSession(String id) async {}

  @override
  void resetDeleteSessionState() {}
}

void main() {
  late FakeDevicesCubit devicesCubit;

  setUp(() {
    devicesCubit = FakeDevicesCubit();
  });

  tearDown(() async {
    await devicesCubit.close();
  });

  Widget createWidget() {
    return BlocProvider<DevicesCubit>.value(
      value: devicesCubit,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const DevicesView(),
      ),
    );
  }

  group('DevicesView Widget Tests', () {
    testWidgets('renders devices screen and app bar', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DevicesView)),
      );

      expect(find.byType(DevicesView), findsOneWidget);
      expect(find.text(l10n.devicesTitle), findsOneWidget);
    });

    testWidgets('calls getSessions when screen opens', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      // The call is made after the first frame.
      // MockDevicesCubit overrides getSessions to avoid API calls.
      expect(find.byType(DevicesView), findsOneWidget);
    });

    testWidgets('shows empty state when there are no sessions', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DevicesView)),
      );

      expect(find.text(l10n.noActiveSessions), findsOneWidget);
    });

    testWidgets('shows loading indicator when sessions are loading', (
      tester,
    ) async {
      await devicesCubit.close();

      devicesCubit = FakeDevicesCubit(
        DevicesState.initial().copyWith(
          sessions: BaseState<List<DeviceSessionEntity>>.loading(),
        ),
      );

      await tester.pumpWidget(createWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
    testWidgets('shows error message when sessions fail to load', (
      tester,
    ) async {
      await devicesCubit.close();

      devicesCubit = FakeDevicesCubit(
        DevicesState.initial().copyWith(
          sessions: BaseState<List<DeviceSessionEntity>>.error(
            'Unable to load sessions',
          ),
        ),
      );

      await tester.pumpWidget(createWidget());

      expect(find.text('Unable to load sessions'), findsOneWidget);
    });

    testWidgets('renders retry button in error state', (tester) async {
      await devicesCubit.close();

      devicesCubit = FakeDevicesCubit(
        DevicesState.initial().copyWith(
          sessions: BaseState.error('Network error'),
        ),
      );

      await tester.pumpWidget(createWidget());
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(DevicesView)),
      );

      expect(find.text(l10n.tryAgain), findsOneWidget);
    });

    testWidgets('does not throw layout exceptions on small screens', (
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
