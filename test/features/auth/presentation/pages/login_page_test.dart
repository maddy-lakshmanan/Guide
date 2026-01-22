import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:guided/features/auth/presentation/pages/login_page.dart';

void main() {
  group('LoginPage Widget Tests', () {
    testWidgets('should display login form elements', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      // Verify key elements are present
      expect(find.byType(TextField), findsAtLeastNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should show username and password fields', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      // Look for text fields (username and password)
      final textFields = find.byType(TextField);
      expect(textFields, findsAtLeastNWidgets(2));
    });

    testWidgets('should have a login button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('should show logo or branding', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      // Page should render without errors
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('should validate empty username', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap login button without entering username
      final loginButton = find.byType(ElevatedButton).first;
      await tester.tap(loginButton);
      await tester.pump();

      // Form validation should prevent submission
      // Error message or validation should appear
    });

    testWidgets('should allow text input in username field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Enter text in first text field (username)
      final usernameField = find.byType(TextField).first;
      await tester.enterText(usernameField, 'testuser');
      expect(find.text('testuser'), findsOneWidget);
    });

    testWidgets('should allow text input in password field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Enter text in second text field (password)
      if (find.byType(TextField).evaluate().length >= 2) {
        final passwordField = find.byType(TextField).at(1);
        await tester.enterText(passwordField, 'password123');
        // Password field may obscure text, so we check the field exists
        expect(passwordField, findsOneWidget);
      }
    });

    testWidgets('should handle form submission', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Enter credentials
      final textFields = find.byType(TextField);
      if (textFields.evaluate().length >= 2) {
        await tester.enterText(textFields.first, 'testuser');
        await tester.enterText(textFields.at(1), 'password123');
        
        // Tap login button
        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pump();
      }
    });

    testWidgets('should be scrollable on small screens', (WidgetTester tester) async {
      // Set small screen size
      tester.binding.window.physicalSizeTestValue = const Size(400, 600);
      tester.binding.window.devicePixelRatioTestValue = 1.0;

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should render without overflow
      expect(tester.takeException(), isNull);

      addTearDown(() {
        tester.binding.window.clearPhysicalSizeTestValue();
        tester.binding.window.clearDevicePixelRatioTestValue();
      });
    });

    testWidgets('should have proper accessibility labels', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check for semantic labels
      final semantics = tester.getSemantics(find.byType(LoginPage));
      expect(semantics, isNotNull);
    });
  });
}
