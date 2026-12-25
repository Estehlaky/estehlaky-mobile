import 'package:estehlaky/features/profile/presentation/view/widgets/profile_form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('ProfileFormWidgets', () {
    group('buildSectionTitle', () {
      testWidgets('should display title and subtitle', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildSectionTitle(
                context,
                'Personal Information',
                'Manage your personal details',
                Icons.person,
              ),
            ),
          ),
        );

        expect(find.text('Personal Information'), findsOneWidget);
        expect(find.text('Manage your personal details'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget);
      });
    });

    group('buildProfileCard', () {
      testWidgets('should display its children', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildProfileCard(
                context,
                children: const [Text('Profile Card Content')],
              ),
            ),
          ),
        );

        expect(find.text('Profile Card Content'), findsOneWidget);
      });
    });

    group('buildTextField', () {
      late TextEditingController controller;

      setUp(() {
        controller = TextEditingController(text: 'Hesham Mohamed');
      });

      tearDown(() {
        controller.dispose();
      });

      testWidgets('should display label, hint, and controller value', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildTextField(
                context,
                label: 'Full Name',
                hint: 'Enter your full name',
                controller: controller,
                icon: Icons.person,
              ),
            ),
          ),
        );

        expect(find.text('Full Name'), findsOneWidget);
        expect(find.text('Enter your full name'), findsOneWidget);
        expect(find.text('Hesham Mohamed'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget);
      });

      testWidgets('should use the provided keyboard type', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildTextField(
                context,
                label: 'Phone',
                hint: 'Enter phone',
                controller: controller,
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
            ),
          ),
        );

        final textFormField = tester.widget<TextFormField>(
          find.byType(TextFormField),
        );

        final textField = tester.widget<TextField>(
          find.descendant(
            of: find.byWidget(textFormField),
            matching: find.byType(TextField),
          ),
        );

        expect(textField.keyboardType, TextInputType.phone);
      });

      testWidgets('should be read only when readOnly is true', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildTextField(
                context,
                label: 'Email',
                hint: 'Enter email',
                controller: controller,
                icon: Icons.email,
                readOnly: true,
              ),
            ),
          ),
        );

        final textFormField = tester.widget<TextFormField>(
          find.byType(TextFormField),
        );

        final textField = tester.widget<TextField>(
          find.descendant(
            of: find.byWidget(textFormField),
            matching: find.byType(TextField),
          ),
        );

        expect(textField.readOnly, true);
      });

      testWidgets('should use the provided maxLines', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildTextField(
                context,
                label: 'Description',
                hint: 'Enter description',
                controller: controller,
                icon: Icons.description,
                maxLines: 3,
              ),
            ),
          ),
        );

        final textFormField = tester.widget<TextFormField>(
          find.byType(TextFormField),
        );

        final textField = tester.widget<TextField>(
          find.descendant(
            of: find.byWidget(textFormField),
            matching: find.byType(TextField),
          ),
        );

        expect(textField.maxLines, 3);
      });

      testWidgets('should display validation error', (tester) async {
        final formKey = GlobalKey<FormState>();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Form(
                key: formKey,
                child: Builder(
                  builder: (context) => ProfileFormWidgets.buildTextField(
                    context,
                    label: 'Full Name',
                    hint: 'Enter your name',
                    controller: controller,
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        controller.clear();

        formKey.currentState!.validate();
        await tester.pump();

        expect(find.text('Please enter your name'), findsOneWidget);
      });
    });

    group('buildDivider', () {
      testWidgets('should display a divider', (tester) async {
        await tester.pumpWidget(
          createTestWidget(ProfileFormWidgets.buildDivider()),
        );

        expect(find.byType(Divider), findsOneWidget);
      });
    });

    group('buildSecurityHint', () {
      testWidgets('should display security information', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) =>
                  ProfileFormWidgets.buildSecurityHint(context),
            ),
          ),
        );

        expect(
          find.text('Your account information is private and securely stored.'),
          findsOneWidget,
        );

        expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      });
    });

    group('buildBottomButton', () {
      testWidgets('should display save button', (tester) async {
        var pressed = false;

        await tester.pumpWidget(
          createTestWidget(
            ProfileFormWidgets.buildBottomButton(
              isLoading: false,
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        );

        expect(find.text('Save Changes'), findsOneWidget);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();

        expect(pressed, true);
      });

      testWidgets('should display loading indicator when loading', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            ProfileFormWidgets.buildBottomButton(
              isLoading: true,
              onPressed: () {},
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Save Changes'), findsNothing);
      });

      testWidgets('should disable button when loading', (tester) async {
        var pressed = false;

        await tester.pumpWidget(
          createTestWidget(
            ProfileFormWidgets.buildBottomButton(
              isLoading: true,
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        );

        final button = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );

        expect(button.onPressed, isNull);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();

        expect(pressed, false);
      });
    });

    group('buildChangePasswordCard', () {
      testWidgets('should display password card information', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildChangePasswordCard(
                context,
                onTap: () {},
              ),
            ),
          ),
        );

        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Update your account password'), findsOneWidget);
        expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      });

      testWidgets('should call onTap when tapped', (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          createTestWidget(
            Builder(
              builder: (context) => ProfileFormWidgets.buildChangePasswordCard(
                context,
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Change Password'));
        await tester.pump();

        expect(tapped, true);
      });
    });
  });
}
