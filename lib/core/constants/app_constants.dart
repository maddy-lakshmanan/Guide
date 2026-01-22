/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Information
  static const String appName = 'Guided';
  static const String appVersion = '1.0.0';

  // Default Credentials (Demo)
  static const String defaultUsername = 'maddy';
  static const String defaultPassword = 'pass';

  // Languages
  static const String languageEnglish = 'en';
  static const String languageSpanish = 'es';
  static const String languageFrench = 'fr';
  static const List<String> supportedLanguages = [
    languageEnglish,
    languageSpanish,
    languageFrench,
  ];

  // Theme Modes
  static const String themeModeLight = 'light';
  static const String themeModeDark = 'dark';
  static const String themeModeSystem = 'system';

  // Attention Status
  static const String attentionStatusFocused = 'focused';
  static const String attentionStatusDistracted = 'distracted';
  static const String attentionStatusIdle = 'idle';

  // Content Types
  static const String contentTypeVideo = 'video';
  static const String contentTypeQuiz = 'quiz';
  static const String contentTypeGame = 'game';
  static const String contentTypeText = 'text';

  // NLU Models
  static const String nluModelText = 'text_model_v1';
  static const String nluModelVoice = 'voice_model_v2';

  // Attention Thresholds
  static const double attentionThresholdFocused = 0.8;
  static const double attentionThresholdDistracted = 0.4;
  
  // Grade-based thresholds
  static const double attentionThresholdGrade02 = 0.6; // Lenient
  static const double attentionThresholdGrade35 = 0.75; // Moderate
  static const double attentionThresholdGrade6Plus = 0.85; // Strict

  // NLU Confidence
  static const double nluConfidenceThreshold = 0.7;

  // Content Cache
  static const int maxCacheSizeMB = 500;
  static const int cacheExpirationDays = 30;

  // Session
  static const Duration sessionTimeout = Duration(hours: 24);
  static const Duration idleTimeout = Duration(minutes: 30);

  // Animation Durations
  static const Duration animationDurationShort = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 350);
  static const Duration animationDurationLong = Duration(milliseconds: 500);

  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration apiConnectionTimeout = Duration(seconds: 10);
}
