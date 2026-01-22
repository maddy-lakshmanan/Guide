import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Service for Firebase Crashlytics operations
class CrashlyticsService {
  final FirebaseCrashlytics _crashlytics;

  CrashlyticsService({FirebaseCrashlytics? crashlytics})
      : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  /// Initialize Crashlytics
  Future<void> initialize() async {
    // Pass all uncaught errors to Crashlytics
    FlutterError.onError = (errorDetails) {
      _crashlytics.recordFlutterFatalError(errorDetails);
    };

    // Pass all uncaught asynchronous errors to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    // Enable Crashlytics collection (can be controlled via Remote Config)
    await _crashlytics.setCrashlyticsCollectionEnabled(true);
  }

  // ==================== ERROR REPORTING ====================

  /// Record a non-fatal error
  Future<void> recordError(
    dynamic error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  /// Record a Flutter error
  Future<void> recordFlutterError(FlutterErrorDetails errorDetails) async {
    await _crashlytics.recordFlutterError(errorDetails);
  }

  /// Record a fatal error
  Future<void> recordFatalError(
    dynamic error,
    StackTrace stackTrace, {
    String? reason,
  }) async {
    await _crashlytics.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: true,
    );
  }

  // ==================== CUSTOM LOGGING ====================

  /// Log a message
  Future<void> log(String message) async {
    await _crashlytics.log(message);
  }

  /// Log with severity
  Future<void> logWithSeverity(String message, String severity) async {
    await _crashlytics.log('[$severity] $message');
  }

  /// Log debug message
  Future<void> logDebug(String message) async {
    await logWithSeverity(message, 'DEBUG');
  }

  /// Log info message
  Future<void> logInfo(String message) async {
    await logWithSeverity(message, 'INFO');
  }

  /// Log warning message
  Future<void> logWarning(String message) async {
    await logWithSeverity(message, 'WARNING');
  }

  /// Log error message
  Future<void> logError(String message) async {
    await logWithSeverity(message, 'ERROR');
  }

  // ==================== USER IDENTIFICATION ====================

  /// Set user identifier
  Future<void> setUserId(String userId) async {
    await _crashlytics.setUserIdentifier(userId);
  }

  /// Clear user identifier
  Future<void> clearUserId() async {
    await _crashlytics.setUserIdentifier('');
  }

  // ==================== CUSTOM KEYS ====================

  /// Set custom key (string)
  Future<void> setCustomKey(String key, String value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Set custom key (int)
  Future<void> setCustomKeyInt(String key, int value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Set custom key (double)
  Future<void> setCustomKeyDouble(String key, double value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Set custom key (bool)
  Future<void> setCustomKeyBool(String key, bool value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Set multiple custom keys
  Future<void> setCustomKeys(Map<String, dynamic> keys) async {
    for (final entry in keys.entries) {
      final value = entry.value;
      if (value is String) {
        await setCustomKey(entry.key, value);
      } else if (value is int) {
        await setCustomKeyInt(entry.key, value);
      } else if (value is double) {
        await setCustomKeyDouble(entry.key, value);
      } else if (value is bool) {
        await setCustomKeyBool(entry.key, value);
      } else {
        await setCustomKey(entry.key, value.toString());
      }
    }
  }

  // ==================== APP-SPECIFIC CONTEXT ====================

  /// Set user context
  Future<void> setUserContext({
    required String userId,
    required String email,
    String? name,
    String? gradeLevel,
  }) async {
    await setUserId(userId);
    await setCustomKeys({
      'user_email': email,
      if (name != null) 'user_name': name,
      if (gradeLevel != null) 'grade_level': gradeLevel,
    });
  }

  /// Set session context
  Future<void> setSessionContext({
    required String sessionId,
    required String screenName,
  }) async {
    await setCustomKeys({
      'session_id': sessionId,
      'current_screen': screenName,
    });
  }

  /// Set lesson context
  Future<void> setLessonContext({
    required String lessonId,
    required String lessonTitle,
    required String subject,
  }) async {
    await setCustomKeys({
      'lesson_id': lessonId,
      'lesson_title': lessonTitle,
      'lesson_subject': subject,
    });
  }

  /// Clear lesson context
  Future<void> clearLessonContext() async {
    await setCustomKeys({
      'lesson_id': '',
      'lesson_title': '',
      'lesson_subject': '',
    });
  }

  /// Set attention monitoring context
  Future<void> setAttentionContext({
    required double attentionScore,
    required bool isMonitoring,
  }) async {
    await setCustomKeys({
      'attention_score': attentionScore,
      'is_monitoring': isMonitoring,
    });
  }

  // ==================== ERROR CONTEXT ====================

  /// Record error with context
  Future<void> recordErrorWithContext({
    required dynamic error,
    required StackTrace? stackTrace,
    String? reason,
    Map<String, dynamic>? customKeys,
    bool fatal = false,
  }) async {
    if (customKeys != null) {
      await setCustomKeys(customKeys);
    }
    await recordError(error, stackTrace, reason: reason, fatal: fatal);
  }

  // ==================== CRASH TESTING ====================

  /// Force a crash (for testing)
  /// Only use in debug mode!
  void forceCrash() {
    if (kDebugMode) {
      _crashlytics.crash();
    }
  }

  /// Test crash reporting
  Future<void> testCrashReporting() async {
    if (kDebugMode) {
      await recordError(
        Exception('Test crash'),
        StackTrace.current,
        reason: 'Testing Crashlytics integration',
      );
    }
  }

  // ==================== CRASH COLLECTION CONTROL ====================

  /// Check if crash collection is enabled
  Future<bool> isCrashlyticsCollectionEnabled() async {
    return await _crashlytics.isCrashlyticsCollectionEnabled();
  }

  /// Enable crash collection
  Future<void> enableCrashCollection() async {
    await _crashlytics.setCrashlyticsCollectionEnabled(true);
  }

  /// Disable crash collection
  Future<void> disableCrashCollection() async {
    await _crashlytics.setCrashlyticsCollectionEnabled(false);
  }

  // ==================== UNSENT REPORTS ====================

  /// Check for unsent reports
  Future<bool> checkForUnsentReports() async {
    return await _crashlytics.checkForUnsentReports();
  }

  /// Send unsent reports
  Future<void> sendUnsentReports() async {
    await _crashlytics.sendUnsentReports();
  }

  /// Delete unsent reports
  Future<void> deleteUnsentReports() async {
    await _crashlytics.deleteUnsentReports();
  }
}
