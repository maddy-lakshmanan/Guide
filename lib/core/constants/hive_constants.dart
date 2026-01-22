/// Hive-related constants for box names and type IDs
class HiveConstants {
  HiveConstants._();

  // Box Names
  static const String userProfilesBox = 'userProfilesBox';
  static const String lessonProgressBox = 'lessonProgressBox';
  static const String offlineContentBox = 'offlineContentBox';
  static const String appConfigBox = 'appConfigBox';

  // Type IDs for HiveType annotations
  static const int userProfileTypeId = 0;
  static const int lessonProgressTypeId = 1;
  static const int offlineContentTypeId = 2;

  // App Config Keys
  static const String keyLastSyncTime = 'lastSyncTime';
  static const String keyAppVersion = 'appVersion';
  static const String keyDeviceId = 'deviceId';
  static const String keyFeatureFlags = 'featureFlags';
  static const String keyRememberedUserId = 'rememberedUserId';
  static const String keyLastUserId = 'lastUserId';  // Key for last logged in user
  static const String keyThemeMode = 'themeMode';
  static const String keyNotificationsEnabled = 'notificationsEnabled';
  static const String keyAudioVolume = 'audioVolume';
  static const String keySelectedLanguage = 'selectedLanguage';
  
  // Feature Flag Keys
  static const String flagLoggingEnabled = 'logging_enabled';
  static const String flagLogLevel = 'log_level';
  static const String flagRemoteLoggingEnabled = 'remote_logging_enabled';
  static const String flagAuthLoggingEnabled = 'auth_logging_enabled';
  static const String flagLearningLoggingEnabled = 'learning_logging_enabled';
  static const String flagAttentionLoggingEnabled = 'attention_logging_enabled';
  static const String flagNluLoggingEnabled = 'nlu_logging_enabled';
  static const String flagMultiUserEnabled = 'multi_user_enabled';
  static const String flagOfflineModeEnabled = 'offline_mode_enabled';
  static const String flagAttentionMonitoringEnabled = 'attention_monitoring_enabled';
  static const String flagNluVoiceEnabled = 'nlu_voice_enabled';
  static const String flagNluTextEnabled = 'nlu_text_enabled';
  static const String flagAutoStartMonitoring = 'auto_start_monitoring';
  static const String flagContentCachingEnabled = 'content_caching_enabled';
  static const String flagLessonProgressSyncEnabled = 'lesson_progress_sync_enabled';
  static const String flagActiveNluModel = 'active_nlu_model';
  static const String flagNluLanguages = 'nlu_languages';
  static const String flagNluConfidenceThreshold = 'nlu_confidence_threshold';
  static const String flagMaxCacheSizeMB = 'max_cache_size_mb';
  static const String flagCacheExpirationDays = 'cache_expiration_days';
  static const String flagAutoDownloadWifiOnly = 'auto_download_wifi_only';
  static const String flagThemeCustomizationEnabled = 'theme_customization_enabled';
  static const String flagVoiceFeedbackEnabled = 'voice_feedback_enabled';
  static const String flagAchievementNotificationsEnabled = 'achievement_notifications_enabled';
}
