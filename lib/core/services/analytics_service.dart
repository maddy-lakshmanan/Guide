import 'package:firebase_analytics/firebase_analytics.dart';

/// Service for Firebase Analytics operations
class AnalyticsService {
  final FirebaseAnalytics _analytics;
  final FirebaseAnalyticsObserver _observer;

  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance,
        _observer = FirebaseAnalyticsObserver(
          analytics: analytics ?? FirebaseAnalytics.instance,
        );

  FirebaseAnalyticsObserver get observer => _observer;

  // ==================== APP LIFECYCLE EVENTS ====================

  /// Log app open
  Future<void> logAppOpen() async {
    await _analytics.logAppOpen();
  }

  /// Log app update
  Future<void> logAppUpdate({
    required String previousVersion,
    required String currentVersion,
  }) async {
    await _analytics.logEvent(
      name: 'app_update',
      parameters: {
        'previous_version': previousVersion,
        'current_version': currentVersion,
      },
    );
  }

  // ==================== SCREEN TRACKING ====================

  /// Log screen view
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }

  // Common screen views
  Future<void> logLoginScreen() async => logScreenView(screenName: 'Login');
  Future<void> logHomeScreen() async => logScreenView(screenName: 'Home');
  Future<void> logLessonLibraryScreen() async => logScreenView(screenName: 'LessonLibrary');
  Future<void> logLessonDetailScreen() async => logScreenView(screenName: 'LessonDetail');
  Future<void> logMonitoringScreen() async => logScreenView(screenName: 'Monitoring');
  Future<void> logProgressScreen() async => logScreenView(screenName: 'Progress');
  Future<void> logSettingsScreen() async => logScreenView(screenName: 'Settings');
  Future<void> logProfileScreen() async => logScreenView(screenName: 'Profile');

  // ==================== USER PROPERTIES ====================

  /// Set user ID
  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  /// Clear user ID
  Future<void> clearUserId() async {
    await _analytics.setUserId(id: null);
  }

  /// Set user property
  Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
  }

  /// Set user properties
  Future<void> setUserProperties(Map<String, String> properties) async {
    for (final entry in properties.entries) {
      await setUserProperty(name: entry.key, value: entry.value);
    }
  }

  // Common user properties
  Future<void> setGradeLevel(String gradeLevel) async {
    await setUserProperty(name: 'grade_level', value: gradeLevel);
  }

  Future<void> setUserType(String userType) async {
    await setUserProperty(name: 'user_type', value: userType);
  }

  Future<void> setAuthProvider(String provider) async {
    await setUserProperty(name: 'auth_provider', value: provider);
  }

  Future<void> setPremiumStatus(bool isPremium) async {
    await setUserProperty(name: 'premium_status', value: isPremium ? 'premium' : 'free');
  }

  // ==================== AUTHENTICATION EVENTS ====================

  /// Log sign up
  Future<void> logSignUp({required String method}) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  /// Log login
  Future<void> logLogin({required String method}) async {
    await _analytics.logLogin(loginMethod: method);
  }

  /// Log logout
  Future<void> logLogout() async {
    await _analytics.logEvent(name: 'logout');
  }

  // ==================== LEARNING EVENTS ====================

  /// Log lesson start
  Future<void> logLessonStart({
    required String lessonId,
    required String lessonTitle,
    required String subject,
    required String difficulty,
  }) async {
    await _analytics.logEvent(
      name: 'lesson_start',
      parameters: {
        'lesson_id': lessonId,
        'lesson_title': lessonTitle,
        'subject': subject,
        'difficulty': difficulty,
      },
    );
  }

  /// Log lesson complete
  Future<void> logLessonComplete({
    required String lessonId,
    required String lessonTitle,
    required int timeSpentSeconds,
    required int xpEarned,
    double? quizScore,
  }) async {
    await _analytics.logEvent(
      name: 'lesson_complete',
      parameters: {
        'lesson_id': lessonId,
        'lesson_title': lessonTitle,
        'time_spent_seconds': timeSpentSeconds,
        'xp_earned': xpEarned,
        if (quizScore != null) 'quiz_score': quizScore,
      },
    );
  }

  /// Log lesson progress update
  Future<void> logLessonProgress({
    required String lessonId,
    required double progress,
  }) async {
    await _analytics.logEvent(
      name: 'lesson_progress',
      parameters: {
        'lesson_id': lessonId,
        'progress': progress,
      },
    );
  }

  /// Log quiz attempt
  Future<void> logQuizAttempt({
    required String lessonId,
    required int questionsTotal,
    required int questionsCorrect,
    required double score,
  }) async {
    await _analytics.logEvent(
      name: 'quiz_attempt',
      parameters: {
        'lesson_id': lessonId,
        'questions_total': questionsTotal,
        'questions_correct': questionsCorrect,
        'score': score,
      },
    );
  }

  // ==================== ATTENTION MONITORING EVENTS ====================

  /// Log attention monitoring start
  Future<void> logAttentionMonitoringStart() async {
    await _analytics.logEvent(name: 'attention_monitoring_start');
  }

  /// Log attention monitoring stop
  Future<void> logAttentionMonitoringStop({
    required int durationSeconds,
    required double averageScore,
  }) async {
    await _analytics.logEvent(
      name: 'attention_monitoring_stop',
      parameters: {
        'duration_seconds': durationSeconds,
        'average_score': averageScore,
      },
    );
  }

  /// Log attention score
  Future<void> logAttentionScore({
    required double score,
    required String context,
  }) async {
    await _analytics.logEvent(
      name: 'attention_score',
      parameters: {
        'score': score,
        'context': context,
      },
    );
  }

  // ==================== GAMIFICATION EVENTS ====================

  /// Log achievement unlocked
  Future<void> logAchievementUnlocked({
    required String achievementId,
    required String achievementName,
    required String category,
  }) async {
    await _analytics.logEvent(
      name: 'unlock_achievement',
      parameters: {
        'achievement_id': achievementId,
        'achievement_name': achievementName,
        'category': category,
      },
    );
  }

  /// Log level up
  Future<void> logLevelUp({
    required int level,
    required int totalXp,
  }) async {
    await _analytics.logLevelUp(
      level: level,
      character: 'learner',
    );
    await _analytics.logEvent(
      name: 'level_up_extended',
      parameters: {
        'level': level,
        'total_xp': totalXp,
      },
    );
  }

  /// Log streak milestone
  Future<void> logStreakMilestone({
    required int streakDays,
  }) async {
    await _analytics.logEvent(
      name: 'streak_milestone',
      parameters: {
        'streak_days': streakDays,
      },
    );
  }

  // ==================== CONTENT EVENTS ====================

  /// Log content download
  Future<void> logContentDownload({
    required String lessonId,
    required String contentType,
    required int sizeBytes,
  }) async {
    await _analytics.logEvent(
      name: 'content_download',
      parameters: {
        'lesson_id': lessonId,
        'content_type': contentType,
        'size_bytes': sizeBytes,
      },
    );
  }

  /// Log video playback
  Future<void> logVideoPlayback({
    required String lessonId,
    required String videoId,
    required int durationSeconds,
    required int watchedSeconds,
  }) async {
    await _analytics.logEvent(
      name: 'video_playback',
      parameters: {
        'lesson_id': lessonId,
        'video_id': videoId,
        'duration_seconds': durationSeconds,
        'watched_seconds': watchedSeconds,
        'completion_rate': (watchedSeconds / durationSeconds * 100).round(),
      },
    );
  }

  // ==================== NLU EVENTS ====================

  /// Log voice command
  Future<void> logVoiceCommand({
    required String intent,
    required double confidence,
    required bool successful,
  }) async {
    await _analytics.logEvent(
      name: 'voice_command',
      parameters: {
        'intent': intent,
        'confidence': confidence,
        'successful': successful,
      },
    );
  }

  /// Log text command
  Future<void> logTextCommand({
    required String intent,
    required double confidence,
    required bool successful,
  }) async {
    await _analytics.logEvent(
      name: 'text_command',
      parameters: {
        'intent': intent,
        'confidence': confidence,
        'successful': successful,
      },
    );
  }

  // ==================== ERROR EVENTS ====================

  /// Log error event
  Future<void> logError({
    required String errorType,
    required String errorMessage,
    String? stackTrace,
  }) async {
    await _analytics.logEvent(
      name: 'error',
      parameters: {
        'error_type': errorType,
        'error_message': errorMessage,
        if (stackTrace != null) 'stack_trace': stackTrace,
      },
    );
  }

  // ==================== CUSTOM EVENTS ====================

  /// Log custom event
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  // ==================== ANALYTICS CONTROL ====================

  /// Enable analytics collection
  Future<void> enableAnalytics() async {
    await _analytics.setAnalyticsCollectionEnabled(true);
  }

  /// Disable analytics collection
  Future<void> disableAnalytics() async {
    await _analytics.setAnalyticsCollectionEnabled(false);
  }

  /// Reset analytics data
  Future<void> resetAnalyticsData() async {
    await _analytics.resetAnalyticsData();
  }
}
