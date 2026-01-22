import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import '../error/exceptions.dart';
import '../utils/logger.dart';
import 'platform_detector.dart';
import '../camera/camera_service.dart';
import '../camera/web_camera_factory.dart';
import '../camera/web_attention_detector.dart';

/// Manager for platform channel communication
class PlatformChannelManager {
  static final PlatformChannelManager _instance = PlatformChannelManager._internal();
  factory PlatformChannelManager() => _instance;
  PlatformChannelManager._internal();

  final _logger = AppLogger();

  // Method Channels
  static const _attentionChannel = MethodChannel('com.guided.attention_monitor');
  static const _nluChannel = MethodChannel('com.guided.nlu_processor');

  // Event Channels
  static const _attentionEventsChannel = EventChannel('com.guided.attention_monitor/events');
  static const _nluEventsChannel = EventChannel('com.guided.nlu_processor/events');

  // Web camera integration
  WebCameraService? _webCameraService;
  WebAttentionDetector? _webAttentionDetector;
  StreamSubscription? _webAttentionSubscription;
  
  // Web simulation controllers (fallback)
  final _attentionStreamController = StreamController<Map<String, dynamic>>.broadcast();
  final _nluStreamController = StreamController<Map<String, dynamic>>.broadcast();
  Timer? _simulationTimer;

  /// Get web camera service instance (web only)
  WebCameraService? get webCameraService => _webCameraService;

  /// Start attention monitoring
  Future<bool> startAttentionMonitoring({
    required Map<String, dynamic> config,
  }) async {
    // For web, use real camera-based monitoring
    if (PlatformDetector.isWeb) {
      try {
        _logger.info(
          'Starting web camera-based attention monitoring',
          logger: 'PlatformChannelManager',
          context: {'config': config},
        );

        // Initialize camera service if not already done
        _webCameraService ??= WebCameraService();
        
        // Initialize camera
        if (_webCameraService!.state == CameraState.uninitialized) {
          final quality = config['quality'] as String? ?? 'medium';
          final cameraQuality = _parseCameraQuality(quality);
          
          await _webCameraService!.initialize(
            quality: cameraQuality,
            facing: CameraFacing.front,
          );
        }

        // Start camera
        await _webCameraService!.start();

        // Initialize attention detector
        _webAttentionDetector ??= WebAttentionDetector(_webCameraService!);
        
        // Start attention detection (10 FPS for ML processing)
        await _webAttentionDetector!.start(fps: 10);

        // Subscribe to attention events and forward to stream
        _webAttentionSubscription?.cancel();
        _webAttentionSubscription = _webAttentionDetector!.attentionStream.listen(
          (attentionData) {
            if (!_attentionStreamController.isClosed) {
              _attentionStreamController.add(attentionData.toMap());
            }
          },
          onError: (error) {
            _logger.error(
              'Web attention stream error',
              error: error,
              logger: 'PlatformChannelManager',
            );
          },
        );

        _logger.info(
          'Web camera attention monitoring started successfully',
          logger: 'PlatformChannelManager',
        );

        return true;
      } catch (e, stackTrace) {
        _logger.error(
          'Failed to start web camera monitoring',
          error: e,
          stackTrace: stackTrace,
          logger: 'PlatformChannelManager',
        );
        
        // Fallback to simulation
        _logger.warning(
          'Falling back to simulated monitoring',
          logger: 'PlatformChannelManager',
        );
        _startSimulatedMonitoring();
        return true;
      }
    }

    try {
      _logger.debug(
        'Starting attention monitoring',
        logger: 'PlatformChannelManager',
        context: {'config': config},
      );

      final result = await _attentionChannel.invokeMethod<bool>(
        'startAttentionMonitoring',
        config,
      );

      _logger.info(
        'Attention monitoring started',
        logger: 'PlatformChannelManager',
        context: {'success': result ?? false},
      );

      return result ?? false;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to start attention monitoring',
        error: e,
        logger: 'PlatformChannelManager',
        context: {'code': e.code, 'message': e.message},
      );
      throw PlatformChannelException(
        message: 'Failed to start attention monitoring: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Stop attention monitoring
  Future<bool> stopAttentionMonitoring() async {
    // For web, stop camera and attention detector
    if (PlatformDetector.isWeb) {
      try {
        _logger.info(
          'Stopping web camera attention monitoring',
          logger: 'PlatformChannelManager',
        );

        // Stop attention detector
        await _webAttentionDetector?.stop();
        
        // Cancel subscription
        await _webAttentionSubscription?.cancel();
        _webAttentionSubscription = null;

        // Stop camera
        await _webCameraService?.stop();

        // Stop simulation fallback
        _stopSimulatedMonitoring();

        _logger.info(
          'Web camera attention monitoring stopped',
          logger: 'PlatformChannelManager',
        );

        return true;
      } catch (e, stackTrace) {
        _logger.error(
          'Error stopping web camera monitoring',
          error: e,
          stackTrace: stackTrace,
          logger: 'PlatformChannelManager',
        );
        return false;
      }
    }

    try {
      _logger.debug(
        'Stopping attention monitoring',
        logger: 'PlatformChannelManager',
      );

      final result = await _attentionChannel.invokeMethod<bool>(
        'stopAttentionMonitoring',
      );

      _logger.info(
        'Attention monitoring stopped',
        logger: 'PlatformChannelManager',
        context: {'success': result ?? false},
      );

      return result ?? false;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to stop attention monitoring',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to stop attention monitoring: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Get attention events stream
  Stream<Map<String, dynamic>> get attentionEventsStream {
    // For web, return simulated stream
    if (PlatformDetector.isWeb) {
      return _attentionStreamController.stream;
    }

    return _attentionEventsChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return Map<String, dynamic>.from(event);
      }
      return <String, dynamic>{};
    });
  }

  /// Start NLU processing
  Future<bool> startNLUProcessing({
    required String model,
    required String language,
  }) async {
    // For web, return true as NLU will be simulated
    if (PlatformDetector.isWeb) {
      _logger.info(
        'Web platform detected - using simulated NLU processing',
        logger: 'PlatformChannelManager',
        context: {'model': model, 'language': language},
      );
      return true;
    }

    try {
      _logger.debug(
        'Starting NLU processing',
        logger: 'PlatformChannelManager',
        context: {'model': model, 'language': language},
      );

      final result = await _nluChannel.invokeMethod<bool>(
        'startNLUProcessing',
        {
          'model': model,
          'language': language,
        },
      );

      _logger.info(
        'NLU processing started',
        logger: 'PlatformChannelManager',
        context: {'success': result ?? false, 'model': model},
      );

      return result ?? false;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to start NLU processing',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to start NLU processing: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Stop NLU processing
  Future<bool> stopNLUProcessing() async {
    // For web, return true
    if (PlatformDetector.isWeb) {
      _logger.info(
        'Web platform detected - stopping simulated NLU processing',
        logger: 'PlatformChannelManager',
      );
      return true;
    }

    try {
      _logger.debug(
        'Stopping NLU processing',
        logger: 'PlatformChannelManager',
      );

      final result = await _nluChannel.invokeMethod<bool>(
        'stopNLUProcessing',
      );

      _logger.info(
        'NLU processing stopped',
        logger: 'PlatformChannelManager',
        context: {'success': result ?? false},
      );

      return result ?? false;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to stop NLU processing',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to stop NLU processing: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Process voice command
  Future<Map<String, dynamic>> processVoiceCommand({
    required dynamic audioData,
  }) async {
    // For web, return simulated result
    if (PlatformDetector.isWeb) {
      _logger.info(
        'Web platform detected - using simulated voice command processing',
        logger: 'PlatformChannelManager',
      );
      return {
        'intent': 'unknown',
        'confidence': 0.0,
        'text': 'Voice commands not supported on web',
      };
    }

    try {
      _logger.debug(
        'Processing voice command',
        logger: 'PlatformChannelManager',
      );

      final result = await _nluChannel.invokeMethod<Map<dynamic, dynamic>>(
        'processVoiceCommand',
        {'audio': audioData},
      );

      final resultMap = result != null
          ? Map<String, dynamic>.from(result)
          : <String, dynamic>{};

      _logger.debug(
        'Voice command processed',
        logger: 'PlatformChannelManager',
        context: {
          'intent': resultMap['intent'],
          'confidence': resultMap['confidence'],
        },
      );

      return resultMap;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to process voice command',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to process voice command: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Process text input
  Future<Map<String, dynamic>> processTextInput({
    required String text,
  }) async {
    try {
      _logger.debug(
        'Processing text input',
        logger: 'PlatformChannelManager',
        context: {'text': text},
      );

      final result = await _nluChannel.invokeMethod<Map<dynamic, dynamic>>(
        'processTextInput',
        {'text': text},
      );

      final resultMap = result != null
          ? Map<String, dynamic>.from(result)
          : <String, dynamic>{};

      _logger.debug(
        'Text input processed',
        logger: 'PlatformChannelManager',
        context: {
          'intent': resultMap['intent'],
          'confidence': resultMap['confidence'],
        },
      );

      return resultMap;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to process text input',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to process text input: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Request necessary permissions
  Future<bool> requestPermissions() async {
    // For web, request camera permissions through WebCameraService
    if (PlatformDetector.isWeb) {
      try {
        _logger.info(
          'Requesting web camera permissions',
          logger: 'PlatformChannelManager',
        );

        // Initialize camera service if not already done
        _webCameraService ??= WebCameraService();

        // Request permissions
        final permissionResult = await _webCameraService!.requestPermissions();

        if (permissionResult.granted) {
          _logger.info(
            'Web camera permissions granted',
            logger: 'PlatformChannelManager',
          );
          return true;
        } else {
          _logger.warning(
            'Web camera permissions denied',
            logger: 'PlatformChannelManager',
            context: {'reason': permissionResult.denialReason},
          );
          return false;
        }
      } catch (e, stackTrace) {
        _logger.error(
          'Error requesting web camera permissions',
          error: e,
          stackTrace: stackTrace,
          logger: 'PlatformChannelManager',
        );
        return false;
      }
    }

    try {
      _logger.debug(
        'Requesting permissions',
        logger: 'PlatformChannelManager',
      );

      final result = await _attentionChannel.invokeMethod<bool>(
        'requestPermissions',
      );

      _logger.info(
        'Permissions requested',
        logger: 'PlatformChannelManager',
        context: {'granted': result ?? false},
      );

      return result ?? false;
    } on PlatformException catch (e) {
      _logger.error(
        'Failed to request permissions',
        error: e,
        logger: 'PlatformChannelManager',
      );
      throw PlatformChannelException(
        message: 'Failed to request permissions: ${e.message}',
        details: {'code': e.code, 'details': e.details},
      );
    }
  }

  /// Get NLU events stream
  Stream<Map<String, dynamic>> get nluEventsStream {
    // For web, return simulated stream
    if (PlatformDetector.isWeb) {
      return _nluStreamController.stream;
    }

    return _nluEventsChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return Map<String, dynamic>.from(event);
      }
      return <String, dynamic>{};
    });
  }

  /// Start simulated monitoring for web
  void _startSimulatedMonitoring() {
    _simulationTimer?.cancel();
    
    // Emit simulated attention data every second
    _simulationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      // Generate realistic attention scores (70-95 range with some variation)
      final baseScore = 82.0;
      final variation = (now.second % 10 - 5) * 2.0; // -10 to +10
      final score = (baseScore + variation).clamp(70.0, 95.0);
      
      _attentionStreamController.add({
        'score': score,
        'status': score >= 80 ? 'focused' : 'distracted',
        'faceDetected': true,
        'timestamp': now.millisecondsSinceEpoch,
        'simulated': true,
      });
      
      _logger.debug(
        'Simulated attention data',
        logger: 'PlatformChannelManager',
        context: {'score': score},
      );
    });
  }

  /// Stop simulated monitoring for web
  void _stopSimulatedMonitoring() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  /// Parse camera quality from string
  CameraQuality _parseCameraQuality(String quality) {
    switch (quality.toLowerCase()) {
      case 'low':
        return CameraQuality.low;
      case 'high':
        return CameraQuality.high;
      case 'veryhigh':
      case 'very_high':
        return CameraQuality.veryHigh;
      case 'medium':
      default:
        return CameraQuality.medium;
    }
  }
}
