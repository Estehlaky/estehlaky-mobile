import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:estehlaky/config/base_state/base_state.dart';
import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/l10n/generated/app_localizations.dart';
import 'package:estehlaky/config/storage/secure_storage_service.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:estehlaky/core/utils/retry_view.dart';
import 'package:estehlaky/features/profile/data/models/profile_models/update_profile_request_model.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/get_profile_entity.dart';
import 'package:estehlaky/features/profile/domain/entities/profile_entities/update_profile_entity.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:estehlaky/features/profile/presentation/cubit/profile_state.dart';
import 'package:estehlaky/features/profile/presentation/view/profile_view.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/profile_header.dart';
import 'package:estehlaky/features/profile/presentation/view/widgets/shimmer/profile_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

class FakeUpdateProfileRequestModel extends Fake
    implements UpdateProfileRequestModel {}

void main() {
  late MockProfileCubit mockProfileCubit;
  late MockSecureStorageService mockSecureStorage;
  late StreamController<ProfileState> profileStateController;
  late ProfileState currentProfileState;
  const profile = GetProfileEntity(
    id: 'user-123',
    email: 'hesham@example.com',
    phone: '+201012345678',
    fullName: 'Hesham Mohamed',
    preferredLanguage: 'ar',
    theme: 'System',
  );

  setUpAll(() {
    registerFallbackValue(FakeUpdateProfileRequestModel());
  });

  setUp(() {
    mockProfileCubit = MockProfileCubit();
    mockSecureStorage = MockSecureStorageService();

    profileStateController = StreamController<ProfileState>.broadcast();
    currentProfileState = ProfileState.initial();

    getIt.registerSingleton<SecureStorageService>(mockSecureStorage);

    when(() => mockSecureStorage.get(any())).thenAnswer((_) async => '');

    when(() => mockProfileCubit.state).thenAnswer((_) => currentProfileState);

    when(() => mockProfileCubit.stream)
        .thenAnswer((_) => profileStateController.stream);

    when(() => mockProfileCubit.getProfile()).thenAnswer((_) async {});

    when(() => mockProfileCubit.updateProfile(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await profileStateController.close();
    await getIt.reset();
  });

  tearDown(() {
    getIt.reset();
  });

  Widget createTestWidget() {
    final router = GoRouter(
      initialLocation: AppRoutes.profileView,
      routes: [
        GoRoute(
          path: AppRoutes.profileView,
          builder: (context, state) => BlocProvider<ProfileCubit>.value(
            value: mockProfileCubit,
            child: const ProfileView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.changePassword,
          builder: (context, state) =>
              const Scaffold(body: Text('Change Password Screen')),
        ),
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }

  group('ProfileView', () {
    testWidgets('should call getProfile when screen opens', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      verify(() => mockProfileCubit.getProfile()).called(1);
    });

    testWidgets('should display ProfileShimmer while loading', (tester) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.loading(),
        ),
      );

      await tester.pumpWidget(createTestWidget());

      expect(find.byType(ProfileShimmer), findsOneWidget);
    });

    testWidgets('should display profile information after success', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final successState = ProfileState.initial().copyWith(
        getProfile: BaseState<GetProfileEntity>.success(profile),
      );

      currentProfileState = successState;
      profileStateController.add(successState);

      await tester.pump();

      expect(find.text('Hesham Mohamed'), findsWidgets);
      expect(find.text('hesham@example.com'), findsOneWidget);
      expect(find.text('01012345678'), findsOneWidget);
    });
    testWidgets('should display profile form sections', (tester) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(ProfileHeader), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(3));
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('should display RetryView when get profile fails', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.error('Network error'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(RetryView), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    });

    testWidgets('should call getProfile again when retry is tapped', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.error('Network error'),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();

      verify(() => mockProfileCubit.getProfile()).called(2);
    });

    testWidgets('should show validation error when name is empty', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      final nameField = find.byType(TextFormField).first;

      await tester.enterText(nameField, '');
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);

      verifyNever(() => mockProfileCubit.updateProfile(any()));
    });
    testWidgets('should show validation error for invalid phone', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      final nameField = find.byType(TextFormField).first;
      final phoneField = find.byType(TextFormField).last;

      await tester.enterText(nameField, 'Hesham Mohamed');
      await tester.enterText(phoneField, '12345');

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();

      final localization = AppLocalizations.of(tester.element(phoneField));

      expect(find.text(localization.invalidEgyptianPhone), findsOneWidget);

      verifyNever(() => mockProfileCubit.updateProfile(any()));
    });

    testWidgets('should call updateProfile with valid form data', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      final nameField = find.byType(TextFormField).first;
      final phoneField = find.byType(TextFormField).last;

      await tester.enterText(nameField, 'Hesham Mohamed');
      await tester.enterText(phoneField, '01012345678');

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();

      final captured = verify(
        () => mockProfileCubit.updateProfile(captureAny()),
      ).captured;

      final request = captured.first as UpdateProfileRequestModel;

      expect(request.fullName, 'Hesham Mohamed');
      expect(request.phoneNumber, '+201012345678');
      expect(request.language, 'en');
      expect(request.profilePictureUrl, isNull);
      expect(request.deviceId, isNull);
    });

    testWidgets('should navigate to change password screen', (tester) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      await tester.ensureVisible(find.text('Change Password'));
      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();

      expect(find.text('Change Password Screen'), findsOneWidget);
    });

    testWidgets('should display loading indicator when updating', (
      tester,
    ) async {
      when(() => mockProfileCubit.state).thenReturn(
        ProfileState.initial().copyWith(
          getProfile: BaseState<GetProfileEntity>.success(profile),
          updateProfile: BaseState<UpdateProfileEntity>.loading(),
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
