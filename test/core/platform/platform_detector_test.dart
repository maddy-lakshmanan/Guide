import 'package:flutter_test/flutter_test.dart';
import 'package:guided/core/platform/platform_detector.dart';

void main() {
  group('PlatformDetector Tests', () {
    test('should identify platform correctly', () {
      // Platform should be one of the supported platforms
      expect(PlatformDetector.platformName, isNotEmpty);
      expect(
        ['web', 'ios', 'android', 'windows', 'macos', 'linux', 'fuchsia', 'unknown'],
        contains(PlatformDetector.platformName),
      );
    });

    test('should determine if running on web', () {
      expect(PlatformDetector.isWeb, isA<bool>());
    });

    test('should determine if running on mobile', () {
      expect(PlatformDetector.isMobile, isA<bool>());
      if (PlatformDetector.isMobile) {
        expect(
          PlatformDetector.isIOS || PlatformDetector.isAndroid,
          isTrue,
        );
      }
    });

    test('should determine if running on desktop', () {
      expect(PlatformDetector.isDesktop, isA<bool>());
      if (PlatformDetector.isDesktop) {
        expect(
          PlatformDetector.isWindows ||
              PlatformDetector.isMacOS ||
              PlatformDetector.isLinux,
          isTrue,
        );
      }
    });

    test('should determine if running on iOS', () {
      expect(PlatformDetector.isIOS, isA<bool>());
    });

    test('should determine if running on Android', () {
      expect(PlatformDetector.isAndroid, isA<bool>());
    });

    test('should determine if running on Windows', () {
      expect(PlatformDetector.isWindows, isA<bool>());
    });

    test('should determine if running on macOS', () {
      expect(PlatformDetector.isMacOS, isA<bool>());
    });

    test('should determine if running on Linux', () {
      expect(PlatformDetector.isLinux, isA<bool>());
    });

    test('should determine if running on Fuchsia', () {
      expect(PlatformDetector.isFuchsia, isA<bool>());
    });

    test('only one platform should be true at a time', () {
      final platforms = [
        PlatformDetector.isIOS,
        PlatformDetector.isAndroid,
        PlatformDetector.isWindows,
        PlatformDetector.isMacOS,
        PlatformDetector.isLinux,
        PlatformDetector.isFuchsia,
      ];

      // On web, all should be false
      // On native, exactly one should be true
      if (PlatformDetector.isWeb) {
        expect(platforms.every((p) => p == false), isTrue);
      } else {
        expect(platforms.where((p) => p == true).length, equals(1));
      }
    });

    test('should indicate camera support correctly', () {
      expect(PlatformDetector.supportsCameraAccess, isA<bool>());
      // Camera should be supported on mobile, desktop, and web
      if (PlatformDetector.isMobile ||
          PlatformDetector.isDesktop ||
          PlatformDetector.isWeb) {
        expect(PlatformDetector.supportsCameraAccess, isTrue);
      }
    });

    test('platform name should match platform checks', () {
      final name = PlatformDetector.platformName;

      switch (name) {
        case 'web':
          expect(PlatformDetector.isWeb, isTrue);
          break;
        case 'ios':
          expect(PlatformDetector.isIOS, isTrue);
          break;
        case 'android':
          expect(PlatformDetector.isAndroid, isTrue);
          break;
        case 'windows':
          expect(PlatformDetector.isWindows, isTrue);
          break;
        case 'macos':
          expect(PlatformDetector.isMacOS, isTrue);
          break;
        case 'linux':
          expect(PlatformDetector.isLinux, isTrue);
          break;
        case 'fuchsia':
          expect(PlatformDetector.isFuchsia, isTrue);
          break;
        case 'unknown':
          // All should be false
          expect(PlatformDetector.isWeb, isFalse);
          expect(PlatformDetector.isIOS, isFalse);
          expect(PlatformDetector.isAndroid, isFalse);
          expect(PlatformDetector.isWindows, isFalse);
          expect(PlatformDetector.isMacOS, isFalse);
          expect(PlatformDetector.isLinux, isFalse);
          expect(PlatformDetector.isFuchsia, isFalse);
          break;
      }
    });

    test('mobile and desktop should be mutually exclusive', () {
      if (PlatformDetector.isMobile) {
        expect(PlatformDetector.isDesktop, isFalse);
      }
      if (PlatformDetector.isDesktop) {
        expect(PlatformDetector.isMobile, isFalse);
      }
    });
  });
}
