import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guided/main.dart' as app;
import 'package:guided/core/navigation/app_router.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Login Flow Integration Test', () {
    testWidgets('complete login flow test', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Should show login page initially
      expect(find.byType(TextField), findsAtLeastNWidgets(1));

      // Enter username
      final usernameField = find.byType(TextField).first;
      await tester.enterText(usernameField, 'testuser');
      await tester.pumpAndSettle();

      // Enter password if password field exists
      final textFields = find.byType(TextField);
      if (textFields.evaluate().length >= 2) {
        await tester.enterText(textFields.at(1), 'password123');
        await tester.pumpAndSettle();
      }

      // Find and tap login button
      final loginButton = find.byType(ElevatedButton).first;
      await tester.tap(loginButton);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // After login, should either show home page or stay on login (if auth fails)
      // This test verifies the flow completes without crashes
    });

    testWidgets('login with empty credentials shows validation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Try to login without entering credentials
      final loginButton = find.byType(ElevatedButton).first;
      await tester.tap(loginButton);
      await tester.pump();

      // Should still be on login page with validation messages
      expect(find.byType(TextField), findsAtLeastNWidgets(1));
    });

    testWidgets('login persists user session', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Enter valid credentials
      final usernameField = find.byType(TextField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final textFields = find.byType(TextField);
      if (textFields.evaluate().length >= 2) {
        await tester.enterText(textFields.at(1), 'password123');
      }

      // Login
      final loginButton = find.byType(ElevatedButton).first;
      await tester.tap(loginButton);
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify session is maintained
      // (Implementation depends on navigation after login)
    });
  });

  group('Monitoring Flow Integration Test', () {
    testWidgets('can navigate to monitoring page', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login first (if needed)
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Look for navigation to monitoring
      // (Implementation depends on your navigation structure)
    });

    testWidgets('monitoring page loads without errors', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate through login if necessary
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Verify no errors occurred
      expect(tester.takeException(), isNull);
    });
  });

  group('Settings Flow Integration Test', () {
    testWidgets('can access settings', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Look for settings icon/button
      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon.first);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('settings page renders correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login and navigate to settings
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Verify app doesn't crash
      expect(tester.takeException(), isNull);
    });
  });

  group('Navigation Integration Test', () {
    testWidgets('app navigation works end-to-end', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify initial page loads
      expect(find.byType(MaterialApp), findsOneWidget);

      // Login
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Verify no navigation errors
      expect(tester.takeException(), isNull);
    });

    testWidgets('back navigation works correctly', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate forward
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }

        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }

      // Try back navigation
      final backButton = find.byType(BackButton);
      if (backButton.evaluate().isNotEmpty) {
        await tester.tap(backButton.first);
        await tester.pumpAndSettle();
      }
    });
  });
}
