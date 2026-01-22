import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform detector utility to identify the current platform
class PlatformDetector {
  PlatformDetector._();

  /// Check if running on web
  static bool get isWeb => kIsWeb;

  /// Check if running on mobile (iOS or Android)
  static bool get isMobile => isIOS || isAndroid;

  /// Check if running on desktop (Windows, macOS, or Linux)
  static bool get isDesktop => isWindows || isMacOS || isLinux;

  /// Check if running on iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Check if running on Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Check if running on Windows
  static bool get isWindows => !kIsWeb && Platform.isWindows;

  /// Check if running on macOS
  static bool get isMacOS => !kIsWeb && Platform.isMacOS;

  /// Check if running on Linux
  static bool get isLinux => !kIsWeb && Platform.isLinux;

  /// Check if running on Fuchsia
  static bool get isFuchsia => !kIsWeb && Platform.isFuchsia;

  /// Get the platform name as a string
  static String get platformName {
    if (isWeb) return 'web';
    if (isIOS) return 'ios';
    if (isAndroid) return 'android';
    if (isWindows) return 'windows';
    if (isMacOS) return 'macos';
    if (isLinux) return 'linux';
    if (isFuchsia) return 'fuchsia';
    return 'unknown';
  }

  /// Check if the platform supports camera access
  static bool get supportsCameraAccess {
    return isMobile || isDesktop || isWeb;
  }

  /// Check if the platform supports native attention monitoring
  static bool get supportsNativeAttentionMonitoring {
    return isMobile || isMacOS || isWindows;
  }

  /// Check if the platform supports native NLU processing
  static bool get supportsNativeNLU {
    return isMobile || isMacOS || isWindows;
  }

  /// Check if the platform supports offline storage
  static bool get supportsOfflineStorage => true;

  /// Check if the platform requires permissions for camera
  static bool get requiresCameraPermission {
    return isMobile || isMacOS;
  }

  /// Check if the platform requires permissions for microphone
  static bool get requiresMicrophonePermission {
    return isMobile || isMacOS;
  }

  /// Get the operating system version
  static String get osVersion {
    if (kIsWeb) return 'Web';
    try {
      return Platform.operatingSystemVersion;
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Get the number of processors
  static int get numberOfProcessors {
    if (kIsWeb) return 0;
    try {
      return Platform.numberOfProcessors;
    } catch (e) {
      return 0;
    }
  }

  /// Get the platform locale
  static String get locale {
    if (kIsWeb) return 'en_US';
    try {
      return Platform.localeName;
    } catch (e) {
      return 'en_US';
    }
  }
}
