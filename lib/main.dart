import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/hive_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'features/auth/data/models/user_profile_model.dart';
import 'features/learning/data/models/lesson_progress_model.dart';
import 'features/learning/data/models/offline_content_model.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/attention_monitoring/presentation/pages/monitoring_page.dart';
import 'providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize logger
  AppLogger().init(
    level: Level.debug,
    enableLogging: true,
  );

  final logger = AppLogger();
  logger.info(
    'Application starting',
    logger: 'main',
    context: {
      'appName': AppConstants.appName,
      'version': AppConstants.appVersion,
    },
    tags: ['startup'],
  );

  try {
    // Initialize Hive
    await Hive.initFlutter();
    logger.info('Hive initialized', logger: 'main', tags: ['startup']);

    // Register Hive adapters
    Hive.registerAdapter(UserProfileModelAdapter());
    Hive.registerAdapter(LessonProgressModelAdapter());
    Hive.registerAdapter(OfflineContentModelAdapter());
    logger.info('Hive adapters registered', logger: 'main', tags: ['startup']);

    // Open Hive boxes
    await Hive.openBox<UserProfileModel>(HiveConstants.userProfilesBox);
    await Hive.openBox<LessonProgressModel>(HiveConstants.lessonProgressBox);
    await Hive.openBox<OfflineContentModel>(HiveConstants.offlineContentBox);
    await Hive.openBox(HiveConstants.appConfigBox);
    logger.info('Hive boxes opened', logger: 'main', tags: ['startup']);

    // Seed demo user if not exists
    await _seedDemoUser();

    logger.info(
      'Application initialization complete',
      logger: 'main',
      tags: ['startup'],
    );
  } catch (e, stackTrace) {
    logger.fatal(
      'Failed to initialize application',
      error: e,
      stackTrace: stackTrace,
      logger: 'main',
    );
    rethrow;
  }

  runApp(
    const ProviderScope(
      child: GuidedApp(),
    ),
  );
}

/// Seed demo user for testing
Future<void> _seedDemoUser() async {
  final logger = AppLogger();

  try {
    final userBox = Hive.box<UserProfileModel>(HiveConstants.userProfilesBox);

    // Check if demo user exists
    if (userBox.get(AppConstants.defaultUsername) == null) {
      final demoUser = UserProfileModel(
        userId: AppConstants.defaultUsername,
        userName: 'Maddy',
        dateOfBirth: '2010-01-01T00:00:00.000Z',
        gradeLevel: 5,
        preferredLanguage: AppConstants.languageEnglish,
        learningGoals: ['improve reading', 'basic math', 'science exploration'],
      );

      await userBox.put(AppConstants.defaultUsername, demoUser);

      logger.info(
        'Demo user created',
        logger: 'main',
        context: {'userId': AppConstants.defaultUsername},
        tags: ['startup', 'demo'],
      );
    } else {
      logger.debug(
        'Demo user already exists',
        logger: 'main',
        tags: ['startup'],
      );
    }
  } catch (e, stackTrace) {
    logger.error(
      'Failed to seed demo user',
      error: e,
      stackTrace: stackTrace,
      logger: 'main',
    );
  }
}

/// Main application widget
class GuidedApp extends ConsumerWidget {
  const GuidedApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isLoggedIn = ref.watch(isLoggedInProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _getThemeMode(themeMode),

      // Initial route based on login status
      home: isLoggedIn ? const MonitoringPage() : const LoginPage(),

      // Route configuration (for future navigation)
      routes: {
        '/login': (context) => const LoginPage(),
        '/monitoring': (context) => const MonitoringPage(),
      },

      // Builder for global error handling
      builder: (context, child) {
        return child ?? const SizedBox.shrink();
      },
    );
  }

  /// Convert theme mode string to ThemeMode enum
  ThemeMode _getThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
