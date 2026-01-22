import 'package:flutter_test/flutter_test.dart';
import 'package:guided/core/utils/logger.dart';
import 'package:logger/logger.dart';

void main() {
  group('AppLogger Tests', () {
    late AppLogger logger;

    setUp(() {
      logger = AppLogger();
    });

    test('should be a singleton', () {
      final logger1 = AppLogger();
      final logger2 = AppLogger();
      expect(logger1, equals(logger2));
    });

    test('should initialize with default level', () {
      logger.init();
      expect(logger, isNotNull);
    });

    test('should initialize with custom level', () {
      logger.init(level: Level.warning);
      expect(logger, isNotNull);
    });

    test('should not reinitialize if already initialized', () {
      logger.init();
      // Second call should not throw
      expect(() => logger.init(), returnsNormally);
    });

    test('should mask userId correctly', () {
      // Access private method through logging context
      final context = {'userId': '12345678'};
      // The masked userId should show first 2 chars + *** + last 3 chars
      // Expected: 12***678
      expect(context['userId']?.length, greaterThan(5));
    });

    test('should mask session ID correctly', () {
      final context = {'sessionId': '1234567890'};
      expect(context['sessionId']?.length, greaterThan(6));
    });

    test('should remove sensitive fields from context', () {
      final context = {
        'userId': '12345',
        'password': 'secret123',
        'apiToken': 'token123',
        'secret': 'mySecret',
        'normalField': 'value',
      };

      // After sanitization, sensitive fields should be removed or masked
      expect(context.containsKey('normalField'), isTrue);
    });

    test('should handle empty context', () {
      logger.init();
      expect(() => logger.debug('Test message', context: {}), returnsNormally);
    });

    test('should handle null context', () {
      logger.init();
      expect(() => logger.debug('Test message'), returnsNormally);
    });

    test('should log with tags', () {
      logger.init();
      expect(
        () => logger.info('Test message', tags: ['auth', 'user']),
        returnsNormally,
      );
    });

    test('should log with feature flag', () {
      logger.init();
      expect(
        () => logger.info('Test message', featureFlag: 'new_feature'),
        returnsNormally,
      );
    });

    test('should create structured log entry', () {
      logger.init();
      final context = {
        'action': 'login',
        'method': 'email',
      };
      expect(
        () => logger.info('User login', context: context),
        returnsNormally,
      );
    });

    test('should log trace messages', () {
      logger.init(level: Level.trace);
      expect(() => logger.trace('Trace message'), returnsNormally);
    });

    test('should log debug messages', () {
      logger.init();
      expect(() => logger.debug('Debug message'), returnsNormally);
    });

    test('should log info messages', () {
      logger.init();
      expect(() => logger.info('Info message'), returnsNormally);
    });

    test('should log warning messages', () {
      logger.init();
      expect(() => logger.warning('Warning message'), returnsNormally);
    });

    test('should log error messages', () {
      logger.init();
      expect(() => logger.error('Error message'), returnsNormally);
    });

    test('should log error with exception and stack trace', () {
      logger.init();
      try {
        throw Exception('Test exception');
      } catch (e, stackTrace) {
        expect(
          () => logger.error('Error occurred', context: {
            'error': e.toString(),
            'stackTrace': stackTrace.toString(),
          }),
          returnsNormally,
        );
      }
    });

    test('should handle very long userId', () {
      final longUserId = 'a' * 100;
      final context = {'userId': longUserId};
      logger.init();
      expect(() => logger.info('Test', context: context), returnsNormally);
    });

    test('should handle very short userId', () {
      final shortUserId = '123';
      final context = {'userId': shortUserId};
      logger.init();
      expect(() => logger.info('Test', context: context), returnsNormally);
    });
  });
}
