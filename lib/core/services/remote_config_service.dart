import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Service for Firebase Remote Config operations
class RemoteConfigService {
  final FirebaseRemoteConfig _remoteConfig;

  RemoteConfigService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  /// Initialize Remote Config with defaults
  Future<void> initialize({
    Duration minimumFetchInterval = const Duration(hours: 1),
    Duration fetchTimeout = const Duration(seconds: 10),
  }) async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: fetchTimeout,
        minimumFetchInterval: minimumFetchInterval,
      ),
    );

    // Set default values
    await _remoteConfig.setDefaults(_defaultConfigs);

    // Fetch and activate
    await fetchAndActivate();
  }

  /// Fetch and activate remote config
  Future<bool> fetchAndActivate() async {
    try {
      return await _remoteConfig.fetchAndActivate();
    } catch (e) {
      print('Error fetching remote config: $e');
      return false;
    }
  }

  // ==================== FEATURE FLAGS ====================

  /// Check if a feature is enabled
  bool isFeatureEnabled(String featureKey) {
    return _remoteConfig.getBool(featureKey);
  }

  /// Get feature flag with default
  bool getFeatureFlag(String key, {bool defaultValue = false}) {
    try {
      return _remoteConfig.getBool(key);
    } catch (e) {
      return defaultValue;
    }
  }

  // ==================== COMMON FEATURE FLAGS ====================

  bool get isDarkModeEnabled => isFeatureEnabled('enable_dark_mode');
  bool get isGoogleSignInEnabled => isFeatureEnabled('enable_google_signin');
  bool get isAnonymousSignInEnabled => isFeatureEnabled('enable_anonymous_signin');
  bool get isOfflineModeEnabled => isFeatureEnabled('enable_offline_mode');
  bool get isAttentionMonitoringEnabled => isFeatureEnabled('enable_attention_monitoring');
  bool get isNLUEnabled => isFeatureEnabled('enable_nlu');
  bool get isCrashlyticsEnabled => isFeatureEnabled('enable_crashlytics');
  bool get isAnalyticsEnabled => isFeatureEnabled('enable_analytics');
  bool get isPerformanceMonitoringEnabled => isFeatureEnabled('enable_performance_monitoring');

  // ==================== A/B TESTING ====================

  /// Get A/B test variant
  String getABTestVariant(String testKey, {String defaultVariant = 'control'}) {
    try {
      return _remoteConfig.getString(testKey);
    } catch (e) {
      return defaultVariant;
    }
  }

  // Common A/B tests
  String get onboardingVariant => getABTestVariant('onboarding_flow_variant');
  String get homeScreenVariant => getABTestVariant('home_screen_variant');
  String get lessonCardVariant => getABTestVariant('lesson_card_variant');

  // ==================== CONFIGURATION VALUES ====================

  /// Get string configuration
  String getString(String key, {String defaultValue = ''}) {
    try {
      return _remoteConfig.getString(key);
    } catch (e) {
      return defaultValue;
    }
  }

  /// Get int configuration
  int getInt(String key, {int defaultValue = 0}) {
    try {
      return _remoteConfig.getInt(key);
    } catch (e) {
      return defaultValue;
    }
  }

  /// Get double configuration
  double getDouble(String key, {double defaultValue = 0.0}) {
    try {
      return _remoteConfig.getDouble(key);
    } catch (e) {
      return defaultValue;
    }
  }

  /// Get JSON configuration
  Map<String, dynamic> getJson(String key) {
    try {
      final value = _remoteConfig.getValue(key);
      return value.asString().isEmpty ? {} : value.asString() as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  // ==================== COMMON CONFIGURATIONS ====================

  // App configuration
  String get appMinVersion => getString('app_min_version', defaultValue: '1.0.0');
  String get appLatestVersion => getString('app_latest_version', defaultValue: '1.0.0');
  bool get isMaintenanceMode => getFeatureFlag('maintenance_mode', defaultValue: false);
  String get maintenanceMessage => getString('maintenance_message', defaultValue: 'App is under maintenance');

  // Content configuration
  int get maxCachedLessons => getInt('max_cached_lessons', defaultValue: 10);
  int get maxVideoQuality => getInt('max_video_quality', defaultValue: 720);
  int get maxDownloadSize => getInt('max_download_size_mb', defaultValue: 100);

  // Performance configuration
  int get maxAttentionLogDays => getInt('max_attention_log_days', defaultValue: 30);
  int get cacheExpirationDays => getInt('cache_expiration_days', defaultValue: 7);
  int get syncIntervalMinutes => getInt('sync_interval_minutes', defaultValue: 15);

  // Attention monitoring configuration
  double get attentionThresholdLow => getDouble('attention_threshold_low', defaultValue: 40.0);
  double get attentionThresholdMedium => getDouble('attention_threshold_medium', defaultValue: 70.0);
  int get attentionCheckIntervalSeconds => getInt('attention_check_interval_seconds', defaultValue: 5);

  // Gamification configuration
  int get dailyLessonGoal => getInt('daily_lesson_goal', defaultValue: 3);
  int get xpPerLesson => getInt('xp_per_lesson', defaultValue: 100);
  int get xpPerQuiz => getInt('xp_per_quiz', defaultValue: 50);
  int get streakBonusMultiplier => getInt('streak_bonus_multiplier', defaultValue: 2);

  // NLU configuration
  double get nluConfidenceThreshold => getDouble('nlu_confidence_threshold', defaultValue: 0.7);
  int get maxNLURetries => getInt('max_nlu_retries', defaultValue: 3);

  // ==================== DEFAULT CONFIGURATIONS ====================

  static const Map<String, dynamic> _defaultConfigs = {
    // Feature flags
    'enable_dark_mode': true,
    'enable_google_signin': true,
    'enable_anonymous_signin': true,
    'enable_offline_mode': true,
    'enable_attention_monitoring': true,
    'enable_nlu': true,
    'enable_crashlytics': true,
    'enable_analytics': true,
    'enable_performance_monitoring': true,

    // A/B tests
    'onboarding_flow_variant': 'control',
    'home_screen_variant': 'control',
    'lesson_card_variant': 'control',

    // App configuration
    'app_min_version': '1.0.0',
    'app_latest_version': '1.0.0',
    'maintenance_mode': false,
    'maintenance_message': 'App is under maintenance. Please try again later.',

    // Content configuration
    'max_cached_lessons': 10,
    'max_video_quality': 720,
    'max_download_size_mb': 100,

    // Performance configuration
    'max_attention_log_days': 30,
    'cache_expiration_days': 7,
    'sync_interval_minutes': 15,

    // Attention monitoring
    'attention_threshold_low': 40.0,
    'attention_threshold_medium': 70.0,
    'attention_check_interval_seconds': 5,

    // Gamification
    'daily_lesson_goal': 3,
    'xp_per_lesson': 100,
    'xp_per_quiz': 50,
    'streak_bonus_multiplier': 2,

    // NLU
    'nlu_confidence_threshold': 0.7,
    'max_nlu_retries': 3,
  };

  /// Get all config keys and values (for debugging)
  Map<String, dynamic> getAllConfigs() {
    final allKeys = _remoteConfig.getAll();
    return allKeys.map((key, value) => MapEntry(key, value.asString()));
  }
}
