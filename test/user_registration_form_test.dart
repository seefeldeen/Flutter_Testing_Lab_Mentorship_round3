import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/widgets/user_registration_form.dart';

void main() {
  group('UserRegistrationForm Widget Tests', () {
    testWidgets('shows error when required fields are empty', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: UserRegistrationForm()),
      ));
      // Tap the register button without filling any fields
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      // Verify error messages
      expect(find.text('Please enter your full name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
    });

    testWidgets('shows error for invalid email format', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: UserRegistrationForm()),
      ));

      await tester.enterText(find.byKey(const Key('emailField')), 'invalidemail');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email'), findsOneWidget);
    });


    testWidgets('shows error for weak password', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: UserRegistrationForm()),
      ));

      await tester.enterText(find.byKey(const Key('passwordField')), 'weak');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(find.text('Password is too weak'), findsOneWidget);
    });

    testWidgets('shows error when passwords do not match', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: UserRegistrationForm()),
      ));

      await tester.enterText(find.byKey(const Key('passwordField')), 'Strong@123');
      await tester.enterText(find.byKey(const Key('confirmPasswordField')), 'Different@123');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('submits form successfully when valid', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: UserRegistrationForm()),
      ));

      await tester.enterText(find.byKey(const Key('nameField')), 'John Doe');
      await tester.enterText(find.byKey(const Key('emailField')), 'john@example.com');
      await tester.enterText(find.byKey(const Key('passwordField')), 'Strong@123');
      await tester.enterText(find.byKey(const Key('confirmPasswordField')), 'Strong@123');

      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pump(); // start the async operation
      await tester.pumpAndSettle(const Duration(seconds: 3)); // wait for simulated API

      expect(find.text('Registration successful!'), findsOneWidget);
    });
  });
}
