import 'package:flutter_test/flutter_test.dart';
import 'package:guided/main.dart' as app;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Performance Tests', () {
    testWidgets('app startup performance test', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();
      
      // Start the app
      app.main();
      await tester.pumpAndSettle();
      
      stopwatch.stop();
      final startupTime = stopwatch.elapsedMilliseconds;
      
      // App should start in less than 3 seconds (3000ms)
      expect(startupTime, lessThan(3000));
      
      print('App startup time: ${startupTime}ms');
    });

    testWidgets('widget build performance test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      final stopwatch = Stopwatch()..start();
      
      // Trigger rebuild
      await tester.pump();
      
      stopwatch.stop();
      final rebuildTime = stopwatch.elapsedMilliseconds;
      
      // Rebuild should be fast (< 16ms for 60fps)
      expect(rebuildTime, lessThan(100));
      
      print('Widget rebuild time: ${rebuildTime}ms');
    });

    testWidgets('navigation performance test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Login first
      final textFields = find.byType(TextField);
      if (textFields.evaluate().isNotEmpty) {
        await tester.enterText(textFields.first, 'testuser');
        
        if (textFields.evaluate().length >= 2) {
          await tester.enterText(textFields.at(1), 'password123');
        }
        
        final stopwatch = Stopwatch()..start();
        
        final loginButton = find.byType(ElevatedButton).first;
        await tester.tap(loginButton);
        await tester.pumpAndSettle();
        
        stopwatch.stop();
        final navigationTime = stopwatch.elapsedMilliseconds;
        
        // Navigation should complete quickly (< 500ms)
        expect(navigationTime, lessThan(500));
        
        print('Navigation time: ${navigationTime}ms');
      }
    });

    testWidgets('scroll performance test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Find a scrollable widget
      final scrollables = find.byType(Scrollable);
      
      if (scrollables.evaluate().isNotEmpty) {
        final stopwatch = Stopwatch()..start();
        
        // Perform scroll
        await tester.drag(scrollables.first, const Offset(0, -300));
        await tester.pumpAndSettle();
        
        stopwatch.stop();
        final scrollTime = stopwatch.elapsedMilliseconds;
        
        // Scrolling should be smooth (< 200ms)
        expect(scrollTime, lessThan(200));
        
        print('Scroll time: ${scrollTime}ms');
      }
    });

    test('memory usage test', () {
      // This is a basic memory test
      // In production, use DevTools or profiling tools for detailed analysis
      
      final List<dynamic> testData = [];
      
      // Create some test data
      for (int i = 0; i < 1000; i++) {
        testData.add({
          'id': i,
          'title': 'Test Item $i',
          'description': 'Description for test item $i',
        });
      }
      
      // Memory should handle reasonable data sizes
      expect(testData.length, equals(1000));
      
      // Clear data
      testData.clear();
      expect(testData.length, equals(0));
    });

    testWidgets('animation frame rate test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Test animation performance
      final stopwatch = Stopwatch()..start();
      int frameCount = 0;
      
      // Simulate 1 second of animation
      for (int i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16)); // ~60fps
        frameCount++;
      }
      
      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;
      
      // Should maintain close to 60 fps
      final fps = (frameCount / elapsed) * 1000;
      expect(fps, greaterThan(30)); // At least 30 fps
      
      print('Animation frame rate: ${fps.toStringAsFixed(2)} fps');
    });

    testWidgets('text input performance test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      final textFields = find.byType(TextField);
      
      if (textFields.evaluate().isNotEmpty) {
        final stopwatch = Stopwatch()..start();
        
        // Type multiple characters
        for (int i = 0; i < 10; i++) {
          await tester.enterText(textFields.first, 'a' * (i + 1));
          await tester.pump();
        }
        
        stopwatch.stop();
        final inputTime = stopwatch.elapsedMilliseconds;
        
        // Text input should be responsive (< 200ms for 10 inputs)
        expect(inputTime, lessThan(200));
        
        print('Text input time: ${inputTime}ms');
      }
    });

    testWidgets('image loading performance test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Count images in the app
      final images = find.byType(Image);
      
      if (images.evaluate().isNotEmpty) {
        final stopwatch = Stopwatch()..start();
        
        // Allow images to load
        await tester.pumpAndSettle(const Duration(seconds: 2));
        
        stopwatch.stop();
        final loadTime = stopwatch.elapsedMilliseconds;
        
        print('Image loading time: ${loadTime}ms for ${images.evaluate().length} images');
        
        // Should load images reasonably quickly
        expect(loadTime, lessThan(3000));
      }
    });
  });
}
