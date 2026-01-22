import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/auth/domain/entities/user_session.dart';
import 'features/auth/domain/entities/app_settings.dart';
import 'features/learning/domain/entities/current_activity.dart';
import 'features/attention_monitoring/domain/entities/attention_data.dart';
import 'features/nlu/domain/entities/nlu_result.dart';
import 'core/constants/hive_constants.dart';
import 'core/utils/logger.dart';

// =============================================================================
// STATE NOTIFIERS
// =============================================================================

/// User Session State Notifier
class UserSessionNotifier extends StateNotifier<UserSession> {
  UserSessionNotifier() : super(UserSession.initial());

  final _logger = AppLogger();

  /// Login user and set session
  void login({
    required String userId,
    required String userName,
    required String preferredLanguage,
  }) {
    _logger.logAuth(
      'User logged in',
      userId: userId,
      success: true,
    );

    state = UserSession(
      userId: userId,
      userName: userName,
      selectedLanguage: preferredLanguage,
      isLoggedIn: true,
      attentionStatus: 'idle',
      activeNLUModel: 'voice_model_v2',
    );
  }

  /// Update attention status
  void updateAttentionStatus(String status) {
    if (state.isLoggedIn) {
      _logger.logAttention(
        'Attention status updated',
        status: status,
      );
      state = state.copyWith(attentionStatus: status);
    }
  }

  /// Update NLU model
  void updateNLUModel(String model) {
    if (state.isLoggedIn) {
      _logger.logNLU(
        'NLU model updated',
        model: model,
      );
      state = state.copyWith(activeNLUModel: model);
    }
  }

  /// Update language
  void updateLanguage(String language) {
    if (state.isLoggedIn) {
      _logger.info(
        'Language updated',
        logger: 'UserSessionNotifier',
        context: {'language': language},
      );
      state = state.copyWith(selectedLanguage: language);
    }
  }

  /// Logout user
  void logout() {
    _logger.logAuth(
      'User logged out',
      userId: state.userId,
      success: true,
    );
    state = UserSession.initial();
  }
}

/// Current Activity State Notifier
class CurrentActivityNotifier extends StateNotifier<CurrentActivity> {
  CurrentActivityNotifier() : super(CurrentActivity.initial());

  final _logger = AppLogger();

  /// Start new activity
  void startActivity({
    required String lessonId,
    required String contentType,
  }) {
    _logger.logLearning(
      'Activity started',
      lessonId: lessonId,
      additionalContext: {'contentType': contentType},
    );

    state = CurrentActivity(
      lessonId: lessonId,
      contentType: contentType,
      progress: 0.0,
    );
  }

  /// Update progress
  void updateProgress(double progress) {
    if (state.hasActiveLesson) {
      // Log only at 10% intervals
      final previousPercentage = state.progressPercentage;
      final newPercentage = (progress * 100).round();

      if (newPercentage % 10 == 0 && newPercentage != previousPercentage) {
        _logger.logLearning(
          'Progress updated',
          lessonId: state.lessonId,
          progress: progress,
        );
      }

      state = state.copyWith(progress: progress);
    }
  }

  /// Complete activity
  void completeActivity() {
    if (state.hasActiveLesson) {
      _logger.logLearning(
        'Activity completed',
        lessonId: state.lessonId,
        progress: 1.0,
      );

      state = state.copyWith(progress: 1.0);
    }
  }

  /// End activity
  void endActivity() {
    _logger.logLearning(
      'Activity ended',
      lessonId: state.lessonId,
      progress: state.progress,
    );

    state = CurrentActivity.initial();
  }
}

/// App Settings State Notifier
class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier() : super(AppSettings.initial()) {
    _loadSettings();
  }

  final _logger = AppLogger();

  /// Load settings from Hive
  Future<void> _loadSettings() async {
    try {
      final box = await Hive.openBox(HiveConstants.appConfigBox);

      final themeMode = box.get(
        HiveConstants.keyThemeMode,
        defaultValue: 'system',
      ) as String;

      final notificationsEnabled = box.get(
        HiveConstants.keyNotificationsEnabled,
        defaultValue: true,
      ) as bool;

      final audioVolume = box.get(
        HiveConstants.keyAudioVolume,
        defaultValue: 0.7,
      ) as double;

      state = AppSettings(
        themeMode: themeMode,
        notificationsEnabled: notificationsEnabled,
        audioVolume: audioVolume,
      );

      _logger.debug(
        'Settings loaded',
        logger: 'AppSettingsNotifier',
        context: state.props.asMap().map((key, value) => MapEntry(key.toString(), value)),
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to load settings',
        error: e,
        stackTrace: stackTrace,
        logger: 'AppSettingsNotifier',
      );
    }
  }

  /// Save settings to Hive
  Future<void> _saveSettings() async {
    try {
      final box = await Hive.openBox(HiveConstants.appConfigBox);

      await box.put(HiveConstants.keyThemeMode, state.themeMode);
      await box.put(HiveConstants.keyNotificationsEnabled, state.notificationsEnabled);
      await box.put(HiveConstants.keyAudioVolume, state.audioVolume);

      _logger.debug(
        'Settings saved',
        logger: 'AppSettingsNotifier',
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to save settings',
        error: e,
        stackTrace: stackTrace,
        logger: 'AppSettingsNotifier',
      );
    }
  }

  /// Update theme mode
  void updateThemeMode(String themeMode) {
    _logger.info(
      'Theme mode updated',
      logger: 'AppSettingsNotifier',
      context: {'themeMode': themeMode},
    );

    state = state.copyWith(themeMode: themeMode);
    _saveSettings();
  }

  /// Toggle notifications
  void toggleNotifications(bool enabled) {
    _logger.info(
      'Notifications toggled',
      logger: 'AppSettingsNotifier',
      context: {'enabled': enabled},
    );

    state = state.copyWith(notificationsEnabled: enabled);
    _saveSettings();
  }

  /// Update audio volume
  void updateAudioVolume(double volume) {
    if (volume >= 0.0 && volume <= 1.0) {
      state = state.copyWith(audioVolume: volume);
      _saveSettings();
    }
  }
}

/// Attention Monitoring State Notifier
class AttentionMonitoringNotifier extends StateNotifier<AttentionData> {
  AttentionMonitoringNotifier() : super(AttentionData.initial());

  final _logger = AppLogger();
  final List<double> _scoreHistory = [];
  static const int _maxHistorySize = 60; // Keep last 60 samples (1 minute at 1 sample/sec)

  /// Update attention data
  void updateAttentionData({
    required double currentScore,
    required String status,
    required bool faceDetected,
    Map<String, dynamic>? additionalMetrics,
  }) {
    // Add to history
    _scoreHistory.add(currentScore);
    if (_scoreHistory.length > _maxHistorySize) {
      _scoreHistory.removeAt(0);
    }

    // Calculate average
    final averageScore = _scoreHistory.isEmpty
        ? 0.0
        : _scoreHistory.reduce((a, b) => a + b) / _scoreHistory.length;

    // Log aggregated data (every minute)
    if (_scoreHistory.length % 60 == 0) {
      _logger.logAttention(
        'Attention data aggregated',
        status: status,
        score: averageScore,
        additionalContext: {
          'currentScore': currentScore,
          'sampleCount': _scoreHistory.length,
        },
      );
    }

    state = AttentionData(
      currentScore: currentScore,
      averageScore: averageScore,
      status: status,
      timestamp: DateTime.now(),
      faceDetected: faceDetected,
      additionalMetrics: additionalMetrics,
    );
  }

  /// Reset monitoring
  void reset() {
    _scoreHistory.clear();
    state = AttentionData.initial();
    _logger.logAttention('Attention monitoring reset');
  }
}

/// NLU State Notifier
class NLUNotifier extends StateNotifier<NLUResult> {
  NLUNotifier() : super(NLUResult.empty());

  final _logger = AppLogger();

  /// Update NLU result
  void updateResult({
    required String intent,
    required double confidence,
    Map<String, dynamic>? entities,
    String? response,
  }) {
    _logger.logNLU(
      'NLU result updated',
      intent: intent,
      confidence: confidence,
    );

    state = NLUResult(
      intent: intent,
      confidence: confidence,
      entities: entities,
      response: response,
      timestamp: DateTime.now(),
    );
  }

  /// Clear result
  void clear() {
    state = NLUResult.empty();
  }
}

// =============================================================================
// PROVIDERS
// =============================================================================

/// User Session Provider
final userSessionProvider =
    StateNotifierProvider<UserSessionNotifier, UserSession>((ref) {
  return UserSessionNotifier();
});

/// Current Activity Provider
final currentActivityProvider =
    StateNotifierProvider<CurrentActivityNotifier, CurrentActivity>((ref) {
  return CurrentActivityNotifier();
});

/// App Settings Provider
final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier();
});

/// Attention Monitoring Provider
final attentionMonitoringProvider =
    StateNotifierProvider<AttentionMonitoringNotifier, AttentionData>((ref) {
  return AttentionMonitoringNotifier();
});

/// NLU Provider
final nluProvider = StateNotifierProvider<NLUNotifier, NLUResult>((ref) {
  return NLUNotifier();
});

// =============================================================================
// DERIVED/COMPUTED PROVIDERS
// =============================================================================

/// Is Logged In Provider
final isLoggedInProvider = Provider<bool>((ref) {
  final session = ref.watch(userSessionProvider);
  return session.isLoggedIn;
});

/// Current User ID Provider
final currentUserIdProvider = Provider<String?>((ref) {
  final session = ref.watch(userSessionProvider);
  return session.userId;
});

/// Attention Status Provider
final attentionStatusProvider = Provider<String>((ref) {
  final session = ref.watch(userSessionProvider);
  return session.attentionStatus;
});

/// Active Language Provider
final activeLanguageProvider = Provider<String>((ref) {
  final session = ref.watch(userSessionProvider);
  return session.selectedLanguage;
});

/// Current Lesson ID Provider
final currentLessonIdProvider = Provider<String?>((ref) {
  final activity = ref.watch(currentActivityProvider);
  return activity.lessonId;
});

/// Theme Mode Provider
final themeModeProvider = Provider<String>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return settings.themeMode;
});
