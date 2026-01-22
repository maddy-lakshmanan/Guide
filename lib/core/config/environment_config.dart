import 'package:flutter/foundation.dart';

/// Environment configuration for different deployment environments
enum Environment {
  development,
  staging,
  production,
}

/// Configuration class for environment-specific settings
class EnvironmentConfig {
  final Environment environment;
  final String firebaseProjectId;
  final String apiBaseUrl;
  final bool enableDebugLogs;
  final bool enableCrashlytics;
  final String googleMapsApiKey;
  final String openAiApiKey;
  
  // Feature flags
  final bool enableAttentionMonitoring;
  final bool enableVoiceCommands;
  final bool enableParentDashboard;
  final bool enableTeacherPortal;
  final bool enableGamification;

  const EnvironmentConfig({
    required this.environment,
    required this.firebaseProjectId,
    required this.apiBaseUrl,
    required this.enableDebugLogs,
    required this.enableCrashlytics,
    required this.googleMapsApiKey,
    required this.openAiApiKey,
    required this.enableAttentionMonitoring,
    required this.enableVoiceCommands,
    required this.enableParentDashboard,
    required this.enableTeacherPortal,
    required this.enableGamification,
  });

  /// Development configuration
  static const development = EnvironmentConfig(
    environment: Environment.development,
    firebaseProjectId: 'guided-app-dev',
    apiBaseUrl: 'https://dev-api.guided.app',
    enableDebugLogs: true,
    enableCrashlytics: false,
    googleMapsApiKey: String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: ''),
    openAiApiKey: String.fromEnvironment('OPENAI_API_KEY', defaultValue: ''),
    enableAttentionMonitoring: true,
    enableVoiceCommands: true,
    enableParentDashboard: true,
    enableTeacherPortal: true,
    enableGamification: true,
  );

  /// Staging configuration
  static const staging = EnvironmentConfig(
    environment: Environment.staging,
    firebaseProjectId: 'guided-app-staging',
    apiBaseUrl: 'https://staging-api.guided.app',
    enableDebugLogs: true,
    enableCrashlytics: true,
    googleMapsApiKey: String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: ''),
    openAiApiKey: String.fromEnvironment('OPENAI_API_KEY', defaultValue: ''),
    enableAttentionMonitoring: true,
    enableVoiceCommands: true,
    enableParentDashboard: true,
    enableTeacherPortal: true,
    enableGamification: true,
  );

  /// Production configuration
  static const production = EnvironmentConfig(
    environment: Environment.production,
    firebaseProjectId: 'guided-app-prod',
    apiBaseUrl: 'https://api.guided.app',
    enableDebugLogs: false,
    enableCrashlytics: true,
    googleMapsApiKey: String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: ''),
    openAiApiKey: String.fromEnvironment('OPENAI_API_KEY', defaultValue: ''),
    enableAttentionMonitoring: true,
    enableVoiceCommands: true,
    enableParentDashboard: true,
    enableTeacherPortal: true,
    enableGamification: true,
  );

  /// Get current environment configuration
  static EnvironmentConfig get current {
    const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'development');
    
    switch (flavor) {
      case 'staging':
        return staging;
      case 'production':
        return production;
      default:
        return development;
    }
  }

  /// Check if running in development mode
  bool get isDevelopment => environment == Environment.development;

  /// Check if running in staging mode
  bool get isStaging => environment == Environment.staging;

  /// Check if running in production mode
  bool get isProduction => environment == Environment.production;

  /// Get environment name as string
  String get environmentName {
    switch (environment) {
      case Environment.development:
        return 'Development';
      case Environment.staging:
        return 'Staging';
      case Environment.production:
        return 'Production';
    }
  }

  @override
  String toString() {
    return 'EnvironmentConfig('
        'environment: $environmentName, '
        'firebaseProjectId: $firebaseProjectId, '
        'apiBaseUrl: $apiBaseUrl, '
        'enableDebugLogs: $enableDebugLogs, '
        'enableCrashlytics: $enableCrashlytics'
        ')';
  }
}
