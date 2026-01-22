import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'core/services/analytics_service.dart';
import 'core/services/crashlytics_service.dart';
import 'core/services/performance_monitoring_service.dart';
import 'core/services/remote_config_service.dart';
import 'core/utils/logger.dart';

/// Firebase initialization and setup
class FirebaseSetup {
  static final AppLogger _logger = AppLogger();

  /// Initialize all Firebase services
  static Future<void> initialize() async {
    try {
      _logger.info('Initializing Firebase...');

      // Initialize Firebase Core
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _logger.info('Firebase Core initialized');

      // Initialize Crashlytics
      await _initializeCrashlytics();

      // Initialize Performance Monitoring
      await _initializePerformanceMonitoring();

      // Initialize Remote Config
      await _initializeRemoteConfig();

      // Initialize Analytics
      await _initializeAnalytics();

      _logger.info('All Firebase services initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize Firebase', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Initialize Crashlytics
  static Future<void> _initializeCrashlytics() async {
    try {
      final crashlytics = CrashlyticsService();
      await crashlytics.initialize();
      _logger.info('Crashlytics initialized');
    } catch (e) {
      _logger.error('Failed to initialize Crashlytics: $e');
    }
  }

  /// Initialize Performance Monitoring
  static Future<void> _initializePerformanceMonitoring() async {
    try {
      final performance = PerformanceMonitoringService();
      await performance.initialize();
      _logger.info('Performance Monitoring initialized');
    } catch (e) {
      _logger.error('Failed to initialize Performance Monitoring: $e');
    }
  }

  /// Initialize Remote Config
  static Future<void> _initializeRemoteConfig() async {
    try {
      final remoteConfig = RemoteConfigService();
      await remoteConfig.initialize();
      _logger.info('Remote Config initialized');
    } catch (e) {
      _logger.error('Failed to initialize Remote Config: $e');
    }
  }

  /// Initialize Analytics
  static Future<void> _initializeAnalytics() async {
    try {
      final analytics = AnalyticsService();
      await analytics.logAppOpen();
      _logger.info('Analytics initialized');
    } catch (e) {
      _logger.error('Failed to initialize Analytics: $e');
    }
  }

  /// Initialize Firebase for Flutter app
  /// This should be called before runApp()
  static Future<void> initializeForApp() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initialize();
  }
}
