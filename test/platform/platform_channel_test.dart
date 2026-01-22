import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Platform Channel Tests', () {
    const MethodChannel channel = MethodChannel('com.guided.app/platform');
    final List<MethodCall> log = <MethodCall>[];

    setUp(() {
      log.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        log.add(methodCall);
        
        // Mock responses for different methods
        switch (methodCall.method) {
          case 'startAttentionMonitoring':
            return {'success': true, 'message': 'Monitoring started'};
          case 'stopAttentionMonitoring':
            return {'success': true, 'message': 'Monitoring stopped'};
          case 'getAttentionScore':
            return {'score': 85.5, 'timestamp': DateTime.now().toIso8601String()};
          case 'checkCameraPermission':
            return {'granted': true};
          case 'requestCameraPermission':
            return {'granted': true};
          case 'checkMicrophonePermission':
            return {'granted': true};
          case 'requestMicrophonePermission':
            return {'granted': true};
          case 'processTextNLU':
            return {
              'intent': 'start_lesson',
              'entities': {'lesson_id': 'math_101'},
              'confidence': 0.95,
            };
          case 'processSpeechNLU':
            return {
              'text': 'start math lesson',
              'intent': 'start_lesson',
              'confidence': 0.90,
            };
          default:
            return null;
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('startAttentionMonitoring method call', () async {
      final result = await channel.invokeMethod('startAttentionMonitoring');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'startAttentionMonitoring');
      expect(result, isA<Map>());
      expect(result['success'], isTrue);
    });

    test('stopAttentionMonitoring method call', () async {
      final result = await channel.invokeMethod('stopAttentionMonitoring');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'stopAttentionMonitoring');
      expect(result, isA<Map>());
      expect(result['success'], isTrue);
    });

    test('getAttentionScore method call', () async {
      final result = await channel.invokeMethod('getAttentionScore');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'getAttentionScore');
      expect(result, isA<Map>());
      expect(result['score'], isA<num>());
      expect(result['score'], greaterThanOrEqualTo(0));
      expect(result['score'], lessThanOrEqualTo(100));
    });

    test('checkCameraPermission method call', () async {
      final result = await channel.invokeMethod('checkCameraPermission');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'checkCameraPermission');
      expect(result, isA<Map>());
      expect(result['granted'], isA<bool>());
    });

    test('requestCameraPermission method call', () async {
      final result = await channel.invokeMethod('requestCameraPermission');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'requestCameraPermission');
      expect(result, isA<Map>());
      expect(result['granted'], isA<bool>());
    });

    test('checkMicrophonePermission method call', () async {
      final result = await channel.invokeMethod('checkMicrophonePermission');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'checkMicrophonePermission');
      expect(result, isA<Map>());
      expect(result['granted'], isA<bool>());
    });

    test('requestMicrophonePermission method call', () async {
      final result = await channel.invokeMethod('requestMicrophonePermission');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'requestMicrophonePermission');
      expect(result, isA<Map>());
      expect(result['granted'], isA<bool>());
    });

    test('processTextNLU method call', () async {
      final result = await channel.invokeMethod('processTextNLU', {
        'text': 'start math lesson',
      });
      
      expect(log, hasLength(1));
      expect(log.first.method, 'processTextNLU');
      expect(log.first.arguments, isA<Map>());
      expect(result, isA<Map>());
      expect(result['intent'], isA<String>());
      expect(result['confidence'], isA<num>());
    });

    test('processSpeechNLU method call', () async {
      final result = await channel.invokeMethod('processSpeechNLU');
      
      expect(log, hasLength(1));
      expect(log.first.method, 'processSpeechNLU');
      expect(result, isA<Map>());
      expect(result['text'], isA<String>());
      expect(result['intent'], isA<String>());
    });

    test('multiple sequential method calls', () async {
      await channel.invokeMethod('checkCameraPermission');
      await channel.invokeMethod('requestCameraPermission');
      await channel.invokeMethod('startAttentionMonitoring');
      await channel.invokeMethod('getAttentionScore');
      await channel.invokeMethod('stopAttentionMonitoring');
      
      expect(log, hasLength(5));
      expect(log[0].method, 'checkCameraPermission');
      expect(log[1].method, 'requestCameraPermission');
      expect(log[2].method, 'startAttentionMonitoring');
      expect(log[3].method, 'getAttentionScore');
      expect(log[4].method, 'stopAttentionMonitoring');
    });

    test('method call with arguments', () async {
      await channel.invokeMethod('processTextNLU', {
        'text': 'show me my progress',
      });
      
      expect(log, hasLength(1));
      expect(log.first.arguments, isA<Map>());
      expect(log.first.arguments['text'], 'show me my progress');
    });

    test('handles missing method gracefully', () async {
      final result = await channel.invokeMethod('nonExistentMethod');
      
      expect(result, isNull);
    });
  });

  group('Platform Channel Event Stream Tests', () {
    const EventChannel eventChannel = EventChannel('com.guided.app/attention_events');

    test('attention events channel exists', () {
      expect(eventChannel, isNotNull);
      expect(eventChannel.name, 'com.guided.app/attention_events');
    });

    // Note: Testing event streams requires more complex setup
    // This test verifies the channel is properly configured
  });
}
