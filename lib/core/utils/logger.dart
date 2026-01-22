import 'package:logger/logger.dart';
import 'dart:convert';

/// Custom logger for the Guided application with structured logging
class AppLogger {
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;
  AppLogger._internal();

  late final Logger _logger;
  bool _isInitialized = false;

  /// Initialize the logger with custom configuration
  void init({
    Level level = Level.debug,
    bool enableLogging = true,
  }) {
    if (_isInitialized) return;

    _logger = Logger(
      filter: ProductionFilter(),
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        printTime: true,
      ),
      level: level,
    );

    _isInitialized = true;
  }

  /// Mask sensitive data in userId (show first 2 + *** + last 3)
  String _maskUserId(String userId) {
    if (userId.length <= 5) return '***';
    return '${userId.substring(0, 2)}***${userId.substring(userId.length - 3)}';
  }

  /// Mask session ID (show *** + last 6)
  String _maskSessionId(String sessionId) {
    if (sessionId.length <= 6) return '***';
    return '***${sessionId.substring(sessionId.length - 6)}';
  }

  /// Create structured log entry
  Map<String, dynamic> _createLogEntry({
    required String logger,
    required String message,
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    final entry = <String, dynamic>{
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'logger': logger,
      'message': message,
    };

    if (context != null) {
      // Mask sensitive fields
      final sanitizedContext = Map<String, dynamic>.from(context);
      if (sanitizedContext.containsKey('userId')) {
        sanitizedContext['userId'] = _maskUserId(sanitizedContext['userId'].toString());
      }
      if (sanitizedContext.containsKey('sessionId')) {
        sanitizedContext['sessionId'] = _maskSessionId(sanitizedContext['sessionId'].toString());
      }
      // Remove any password fields
      sanitizedContext.removeWhere((key, value) => 
        key.toLowerCase().contains('password') || 
        key.toLowerCase().contains('secret') ||
        key.toLowerCase().contains('token')
      );

      entry['context'] = sanitizedContext;
    }

    if (featureFlag != null) {
      entry['featureFlag'] = featureFlag;
    }

    if (tags != null && tags.isNotEmpty) {
      entry['tags'] = tags;
    }

    return entry;
  }

  /// Log TRACE level (detailed execution flow - dev only)
  void trace(
    String message, {
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    _logger.t(jsonEncode(entry));
  }

  /// Log DEBUG level (diagnostic information)
  void debug(
    String message, {
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    _logger.d(jsonEncode(entry));
  }

  /// Log INFO level (general informational messages)
  void info(
    String message, {
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    _logger.i(jsonEncode(entry));
  }

  /// Log WARNING level (potentially harmful situations)
  void warning(
    String message, {
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    _logger.w(jsonEncode(entry));
  }

  /// Log ERROR level (error events that might allow app to continue)
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    
    if (error != null) {
      entry['error'] = error.toString();
    }
    
    _logger.e(jsonEncode(entry), error: error, stackTrace: stackTrace);
  }

  /// Log FATAL level (severe errors causing app termination)
  void fatal(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String logger = 'App',
    Map<String, dynamic>? context,
    String? featureFlag,
    List<String>? tags,
  }) {
    if (!_isInitialized) return;
    final entry = _createLogEntry(
      logger: logger,
      message: message,
      context: context,
      featureFlag: featureFlag,
      tags: tags,
    );
    
    if (error != null) {
      entry['error'] = error.toString();
    }
    
    _logger.f(jsonEncode(entry), error: error, stackTrace: stackTrace);
  }

  /// Log authentication events
  void logAuth(
    String message, {
    String? userId,
    bool success = true,
    Map<String, dynamic>? additionalContext,
  }) {
    final context = <String, dynamic>{
      'success': success,
      if (userId != null) 'userId': userId,
      ...?additionalContext,
    };

    if (success) {
      info(
        message,
        logger: 'AuthService',
        context: context,
        featureFlag: 'auth_logging_enabled',
        tags: ['auth', 'login'],
      );
    } else {
      warning(
        message,
        logger: 'AuthService',
        context: context,
        featureFlag: 'auth_logging_enabled',
        tags: ['auth', 'login_failure'],
      );
    }
  }

  /// Log learning progress events
  void logLearning(
    String message, {
    String? userId,
    String? lessonId,
    double? progress,
    Map<String, dynamic>? additionalContext,
  }) {
    final context = <String, dynamic>{
      if (userId != null) 'userId': userId,
      if (lessonId != null) 'lessonId': lessonId,
      if (progress != null) 'progress': progress,
      ...?additionalContext,
    };

    info(
      message,
      logger: 'LearningService',
      context: context,
      featureFlag: 'learning_logging_enabled',
      tags: ['learning', 'progress'],
    );
  }

  /// Log attention monitoring events
  void logAttention(
    String message, {
    String? status,
    double? score,
    Map<String, dynamic>? additionalContext,
  }) {
    final context = <String, dynamic>{
      if (status != null) 'attentionStatus': status,
      if (score != null) 'score': score,
      ...?additionalContext,
    };

    debug(
      message,
      logger: 'AttentionService',
      context: context,
      featureFlag: 'attention_logging_enabled',
      tags: ['attention', 'monitoring'],
    );
  }

  /// Log NLU processing events
  void logNLU(
    String message, {
    String? intent,
    double? confidence,
    String? model,
    Map<String, dynamic>? additionalContext,
  }) {
    final context = <String, dynamic>{
      if (intent != null) 'intent': intent,
      if (confidence != null) 'confidence': confidence,
      if (model != null) 'model': model,
      ...?additionalContext,
    };

    debug(
      message,
      logger: 'NLUService',
      context: context,
      featureFlag: 'nlu_logging_enabled',
      tags: ['nlu', 'command'],
    );
  }
}
